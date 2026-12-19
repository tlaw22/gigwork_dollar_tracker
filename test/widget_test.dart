import 'package:flutter_test/flutter_test.dart';
import 'package:gigwork_dollar_tracker/main.dart';
import 'package:gigwork_dollar_tracker/models/trip_offer.dart';

void main() {
  group('TripOffer Rating Scale Calculations', () {
    test('rates Amazing Offer when > \$1.20/mi', () {
      final offer = TripOffer(
        id: '1',
        offerAmount: 13.00,
        totalMiles: 10.0, // $1.30/mi
        totalMinutes: 30.0,
      );

      expect(offer.payPerMile, 1.30);
      expect(offer.rating, OfferRating.excellent);
      expect(offer.rating.label, 'Amazing Offer');
    });

    test('rates Good Offer when >= \$1.00/mi and <= \$1.20/mi', () {
      final offer = TripOffer(
        id: '2',
        offerAmount: 10.00,
        totalMiles: 10.0, // $1.00/mi
        totalMinutes: 30.0,
      );

      expect(offer.payPerMile, 1.00);
      expect(offer.rating, OfferRating.good);
      expect(offer.rating.label, 'Good Offer');
    });

    test('rates Fair Offer when >= \$0.80/mi and < \$1.00/mi', () {
      final offer = TripOffer(
        id: '3',
        offerAmount: 9.00,
        totalMiles: 10.0, // $0.90/mi
        totalMinutes: 30.0,
      );

      expect(offer.payPerMile, 0.90);
      expect(offer.rating, OfferRating.fair);
      expect(offer.rating.label, 'Fair Offer');
    });

    test('rates Poor Offer when < \$0.80/mi (below 80% of \$1.00/mi)', () {
      final offer = TripOffer(
        id: '4',
        offerAmount: 7.00,
        totalMiles: 10.0, // $0.70/mi
        totalMinutes: 30.0,
      );

      expect(offer.payPerMile, 0.70);
      expect(offer.rating, OfferRating.poor);
      expect(offer.rating.label, 'Poor Offer');
    });
  });

  group('GigWork Dollar Tracker UI Test', () {
    testWidgets('renders input fields and updates calculated metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(const GigWorkDollarTrackerApp());

      // Verify Title
      expect(find.text('GigWork Tracker'), findsOneWidget);

      // Verify fields exist
      expect(find.text('Total Offer Amount'), findsOneWidget);
      expect(find.text('Total Miles'), findsOneWidget);
      expect(find.text('Total Minutes'), findsOneWidget);

      // Check initial metric calculation from default values (10.00 offer / 9.0 miles = $1.11/mi -> Good Offer)
      expect(find.text('\$1.11'), findsOneWidget);
      expect(find.text('GOOD OFFER'), findsOneWidget);
    });
  });
}
