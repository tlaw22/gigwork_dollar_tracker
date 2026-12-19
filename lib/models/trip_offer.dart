import 'package:flutter/material.dart';

enum OfferRating {
  excellent,
  good,
  fair,
  poor;

  String get label {
    switch (this) {
      case OfferRating.excellent:
        return 'Amazing Offer';
      case OfferRating.good:
        return 'Good Offer';
      case OfferRating.fair:
        return 'Fair Offer';
      case OfferRating.poor:
        return 'Poor Offer';
    }
  }

  Color get color {
    switch (this) {
      case OfferRating.excellent:
        return const Color(0xFF2E7D32); // Deep green
      case OfferRating.good:
        return const Color(0xFF1565C0); // Blue
      case OfferRating.fair:
        return const Color(0xFFE65100); // Orange
      case OfferRating.poor:
        return const Color(0xFFC62828); // Red
    }
  }

  IconData get icon {
    switch (this) {
      case OfferRating.excellent:
        return Icons.star_rounded;
      case OfferRating.good:
        return Icons.thumb_up_rounded;
      case OfferRating.fair:
        return Icons.remove_circle_outline_rounded;
      case OfferRating.poor:
        return Icons.warning_amber_rounded;
    }
  }
}

class TripOffer {
  final String id;
  final double offerAmount; // Total offer ($)
  final double totalMiles; // Total miles (mi)
  final double totalMinutes; // Total minutes (min)
  final DateTime timestamp;

  TripOffer({
    required this.id,
    required this.offerAmount,
    required this.totalMiles,
    required this.totalMinutes,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  TripOffer copyWith({
    double? offerAmount,
    double? totalMiles,
    double? totalMinutes,
  }) {
    return TripOffer(
      id: id,
      offerAmount: offerAmount ?? this.offerAmount,
      totalMiles: totalMiles ?? this.totalMiles,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      timestamp: timestamp,
    );
  }

  double get payPerMile => totalMiles > 0 ? offerAmount / totalMiles : 0.0;

  double get payPerHour =>
      totalMinutes > 0 ? (offerAmount / totalMinutes) * 60 : 0.0;

  double get payPerMinute => totalMinutes > 0 ? offerAmount / totalMinutes : 0.0;

  double get milesPerHour =>
      totalMinutes > 0 ? (totalMiles / totalMinutes) * 60 : 0.0;

  OfferRating get rating {
    final ppm = payPerMile;

    if (ppm > 1.20) {
      return OfferRating.excellent; // Amazing Offer (> $1.20/mi)
    } else if (ppm >= 1.00) {
      return OfferRating.good; // Good Offer (>= $1.00/mi)
    } else if (ppm >= 0.80) {
      return OfferRating.fair; // Fair Offer (>= $0.80/mi)
    } else {
      return OfferRating.poor; // Poor Offer (< $0.80/mi, i.e., below 80% of $1.00/mi)
    }
  }
}
