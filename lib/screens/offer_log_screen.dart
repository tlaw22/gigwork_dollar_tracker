import 'package:flutter/material.dart';
import '../models/trip_offer.dart';
import '../services/app_launcher_service.dart';
import '../services/pdf_export_service.dart';
import '../widgets/trip_history_card.dart';

class OfferLogScreen extends StatelessWidget {
  final List<TripOffer> history;
  final Function(TripOffer) onDeleteOffer;
  final Function(TripOffer, int) onRestoreOffer;
  final Function(TripOffer) onUpdateOffer;
  final VoidCallback onClearAll;

  static const doorDashRed = Color(0xFFFF3008);

  const OfferLogScreen({
    super.key,
    required this.history,
    required this.onDeleteOffer,
    required this.onRestoreOffer,
    required this.onUpdateOffer,
    required this.onClearAll,
  });

  double get _totalEarned =>
      history.fold(0.0, (sum, item) => sum + item.offerAmount);
  double get _totalMiles =>
      history.fold(0.0, (sum, item) => sum + item.totalMiles);
  double get _totalMinutes =>
      history.fold(0.0, (sum, item) => sum + item.totalMinutes);

  double get _avgPayPerMile =>
      _totalMiles > 0 ? _totalEarned / _totalMiles : 0.0;
  double get _avgPayPerHour =>
      _totalMinutes > 0 ? (_totalEarned / _totalMinutes) * 60 : 0.0;

  void _showExportPdfDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: doorDashRed.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf_rounded,
                      color: doorDashRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Export & Share PDF Log',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Generates a formatted PDF report to email or print.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Export Daily PDF
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00875A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.today_rounded,
                      color: Color(0xFF00875A)),
                ),
                title: const Text('Export Daily PDF Log',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle:
                    const Text("Includes offers logged for today's shift"),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.pop(ctx);
                  await PdfExportService.exportAndSharePdf(
                    offers: history,
                    reportType: 'Daily',
                  );
                },
              ),
              const Divider(),

              // Export Weekly PDF
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: doorDashRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.date_range_rounded,
                      color: doorDashRed),
                ),
                title: const Text('Export Weekly PDF Log',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Includes all offers logged this week'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.pop(ctx);
                  await PdfExportService.exportAndSharePdf(
                    offers: history,
                    reportType: 'Weekly',
                  );
                },
              ),
              const Divider(),

              // Export Complete Log
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_rounded,
                      color: Colors.purple),
                ),
                title: const Text('Export Complete History PDF',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Export all saved offers in history'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.pop(ctx);
                  await PdfExportService.exportAndSharePdf(
                    offers: history,
                    reportType: 'Complete',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, TripOffer offer) {
    final offerController =
        TextEditingController(text: offer.offerAmount.toStringAsFixed(2));
    final milesController =
        TextEditingController(text: offer.totalMiles.toStringAsFixed(1));
    final minutesController =
        TextEditingController(text: offer.totalMinutes.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: doorDashRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_rounded, color: doorDashRed, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Correct Log Entry',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit the values below to make a correction to this offer.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: offerController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Total Offer (\$)',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: milesController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Total Miles (mi)',
                  prefixIcon: Icon(Icons.add_road_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minutesController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Total Minutes (min)',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newOffer =
                  double.tryParse(offerController.text.trim()) ?? offer.offerAmount;
              final newMiles =
                  double.tryParse(milesController.text.trim()) ?? offer.totalMiles;
              final newMinutes =
                  double.tryParse(minutesController.text.trim()) ?? offer.totalMinutes;

              if (newOffer > 0 && newMiles > 0 && newMinutes > 0) {
                final updated = offer.copyWith(
                  offerAmount: newOffer,
                  totalMiles: newMiles,
                  totalMinutes: newMinutes,
                );
                onUpdateOffer(updated);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Log entry updated successfully'),
                    backgroundColor: doorDashRed,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: doorDashRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Correction'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Logged Offers (${history.length})',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          // Quick Switcher Button: Uber Driver App
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_taxi_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            tooltip: 'Switch to Uber Driver App',
            onPressed: () => AppLauncherService.launchUberDriver(),
          ),
          // Quick Switcher Button: DoorDash App
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: doorDashRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.takeout_dining_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            tooltip: 'Switch to DoorDash App',
            onPressed: () => AppLauncherService.launchDoorDash(),
          ),
          if (history.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_rounded, color: doorDashRed),
              tooltip: 'Export & Share PDF',
              onPressed: () => _showExportPdfDialog(context),
            ),
            TextButton.icon(
              onPressed: () => _confirmClearAll(context),
              icon: const Icon(Icons.delete_sweep_rounded,
                  size: 20, color: doorDashRed),
              label: const Text(
                'Clear All',
                style: TextStyle(color: doorDashRed, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
      body: history.isEmpty
          ? _buildEmptyState(context)
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // Cumulative Summary Card with PDF Export CTA Button
                  Card(
                    color: isDark
                        ? const Color(0xFF242424)
                        : const Color(0xFFFFF0ED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: doorDashRed.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.analytics_rounded,
                                    color: doorDashRed,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'SHIFT LOG SUMMARY',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: doorDashRed,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _showExportPdfDialog(context),
                                icon: const Icon(Icons.picture_as_pdf_rounded,
                                    size: 16),
                                label: const Text('Export PDF'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: doorDashRed,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  visualDensity: VisualDensity.compact,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSummaryTile(
                                context,
                                'Total Pay',
                                '\$${_totalEarned.toStringAsFixed(2)}',
                              ),
                              _buildSummaryTile(
                                context,
                                'Total Miles',
                                '${_totalMiles.toStringAsFixed(1)} mi',
                              ),
                              _buildSummaryTile(
                                context,
                                'Avg Pay/Mi',
                                '\$${_avgPayPerMile.toStringAsFixed(2)}',
                              ),
                              _buildSummaryTile(
                                context,
                                'Avg Pay/Hr',
                                '\$${_avgPayPerHour.toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tap edit button to correct or swipe to remove',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        '${history.length} Saved',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Swipeable Log List with Edit Option
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: history.length,
                    itemBuilder: (ctx, index) {
                      final item = history[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.horizontal,
                        background: _buildSwipeBackground(
                          context,
                          alignment: Alignment.centerLeft,
                        ),
                        secondaryBackground: _buildSwipeBackground(
                          context,
                          alignment: Alignment.centerRight,
                        ),
                        onDismissed: (direction) {
                          final deletedIndex = index;
                          onDeleteOffer(item);

                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Offer \$${item.offerAmount.toStringAsFixed(2)} removed from log',
                              ),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              action: SnackBarAction(
                                label: 'UNDO',
                                textColor: Colors.yellow,
                                onPressed: () {
                                  onRestoreOffer(item, deletedIndex);
                                },
                              ),
                            ),
                          );
                        },
                        child: TripHistoryCard(
                          offer: item,
                          onEdit: () => _showEditDialog(context, item),
                          onDelete: () {
                            final deletedIndex = index;
                            onDeleteOffer(item);
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Offer \$${item.offerAmount.toStringAsFixed(2)} removed',
                                ),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  textColor: Colors.yellow,
                                  onPressed: () {
                                    onRestoreOffer(item, deletedIndex);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: doorDashRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 64,
                color: doorDashRed,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Logged Offers Yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Calculate trip offers on the main tab and tap "Save Offer to History" to log them here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeBackground(BuildContext context,
      {required Alignment alignment}) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: doorDashRed,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_forever_rounded, color: Colors.white, size: 28),
          SizedBox(width: 8),
          Text(
            'Remove',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTile(BuildContext context, String title, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Logged Offers?'),
        content: const Text(
            'Are you sure you want to remove all logged offers from history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              onClearAll();
              Navigator.pop(ctx);
            },
            child:
                const Text('Clear All', style: TextStyle(color: doorDashRed)),
          ),
        ],
      ),
    );
  }
}
