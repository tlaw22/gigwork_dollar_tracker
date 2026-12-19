import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/trip_offer.dart';

class PdfExportService {
  static Future<void> exportAndSharePdf({
    required List<TripOffer> offers,
    required String reportType, // 'Daily' or 'Weekly'
  }) async {
    final pdf = pw.Document();

    final now = DateTime.now();
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    // Filter offers if Daily or Weekly
    List<TripOffer> filteredOffers;
    String dateRangeText;

    if (reportType == 'Daily') {
      filteredOffers = offers.where((offer) {
        return offer.timestamp.year == now.year &&
            offer.timestamp.month == now.month &&
            offer.timestamp.day == now.day;
      }).toList();
      dateRangeText = dateFormat.format(now);
    } else if (reportType == 'Weekly') {
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      filteredOffers = offers.where((offer) {
        return offer.timestamp.isAfter(
                startOfWeek.subtract(const Duration(seconds: 1))) &&
            offer.timestamp
                .isBefore(endOfWeek.add(const Duration(days: 1)));
      }).toList();
      dateRangeText =
          '${dateFormat.format(startOfWeek)} - ${dateFormat.format(endOfWeek)}';
    } else {
      filteredOffers = offers;
      dateRangeText = 'All Logged Offers (${dateFormat.format(now)})';
    }

    final totalEarned =
        filteredOffers.fold(0.0, (sum, offer) => sum + offer.offerAmount);
    final totalMiles =
        filteredOffers.fold(0.0, (sum, offer) => sum + offer.totalMiles);
    final totalMinutes =
        filteredOffers.fold(0.0, (sum, offer) => sum + offer.totalMinutes);

    final avgPayPerMile =
        totalMiles > 0 ? totalEarned / totalMiles : 0.0;
    final avgPayPerHour =
        totalMinutes > 0 ? (totalEarned / totalMinutes) * 60 : 0.0;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.all(6),
                      decoration: const pw.BoxDecoration(
                        color: PdfColor.fromInt(0xFFFF3008), // DoorDash Red
                        shape: pw.BoxShape.circle,
                      ),
                      child: pw.Text(
                        'GW',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      'GigWork Dollar Tracker',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFF191919),
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  '$reportType Trip Log',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromInt(0xFFFF3008),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Divider(color: PdfColors.grey300, thickness: 1),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(color: PdfColors.grey300, thickness: 1),
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Generated on ${dateFormat.format(now)} at ${timeFormat.format(now)}',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ],
        ),
        build: (context) => [
          // Report Overview Block
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFFFF0ED),
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(
                color: PdfColor.fromInt(0xFFFF3008),
                width: 1,
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'REPORT PERIOD',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFFFF3008),
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      dateRangeText,
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'LOGGED OFFERS',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFFFF3008),
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      '${filteredOffers.length} Trips',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Summary Stats Cards Table
          pw.Table(
            border: pw.TableBorder.all(
              color: PdfColors.grey300,
              width: 1,
            ),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFF7F7F7),
                ),
                children: [
                  _buildSummaryCell('Total Earned',
                      '\$${totalEarned.toStringAsFixed(2)}'),
                  _buildSummaryCell('Total Miles',
                      '${totalMiles.toStringAsFixed(1)} mi'),
                  _buildSummaryCell('Avg Pay/Mile',
                      '\$${avgPayPerMile.toStringAsFixed(2)}/mi'),
                  _buildSummaryCell('Avg Pay/Hour',
                      '\$${avgPayPerHour.toStringAsFixed(2)}/hr'),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          pw.Text(
            'Itemized Trip Details',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromInt(0xFF191919),
            ),
          ),
          pw.SizedBox(height: 8),

          // Itemized Table
          if (filteredOffers.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Center(
                child: pw.Text(
                  'No trip offers logged for this period.',
                  style: const pw.TextStyle(color: PdfColors.grey600),
                ),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              headers: [
                '#',
                'Time',
                'Offer (\$)',
                'Miles',
                'Min',
                '\$/Mile',
                '\$/Hour',
                'Rating',
              ],
              data: List.generate(filteredOffers.length, (index) {
                final item = filteredOffers[index];
                return [
                  '${index + 1}',
                  timeFormat.format(item.timestamp),
                  '\$${item.offerAmount.toStringAsFixed(2)}',
                  '${item.totalMiles.toStringAsFixed(1)} mi',
                  '${item.totalMinutes.toStringAsFixed(0)} min',
                  '\$${item.payPerMile.toStringAsFixed(2)}',
                  '\$${item.payPerHour.toStringAsFixed(2)}',
                  item.rating.label,
                ];
              }),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFFF3008), // DoorDash Red Header
              ),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5),
                ),
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignment: pw.Alignment.center,
              headerAlignment: pw.Alignment.center,
            ),
        ],
      ),
    );

    // Share / Email PDF using Printing package
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          'GigWork_${reportType}_Trip_Log_${dateFormat.format(now).replaceAll(' ', '_').replaceAll(',', '')}.pdf',
    );
  }

  static pw.Widget _buildSummaryCell(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: pw.Column(
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromInt(0xFF191919),
            ),
          ),
        ],
      ),
    );
  }
}
