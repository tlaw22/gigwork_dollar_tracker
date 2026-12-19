import 'package:flutter/material.dart';
import '../models/trip_offer.dart';

class TripHistoryCard extends StatelessWidget {
  final TripOffer offer;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

  const TripHistoryCard({
    super.key,
    required this.offer,
    required this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = offer.rating;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onEdit,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: rating.color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(rating.icon, color: rating.color, size: 22),
        ),
        title: Row(
          children: [
            Text(
              '\$${offer.offerAmount.toStringAsFixed(2)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: rating.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                rating.label.toUpperCase(),
                style: TextStyle(
                  color: rating.color,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              Text(
                '${offer.totalMiles.toStringAsFixed(1)} mi',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Text(' • '),
              Text('${offer.totalMinutes.toStringAsFixed(0)} min'),
              const Text(' • '),
              Text(
                '\$${offer.payPerMile.toStringAsFixed(2)}/mi',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Text(' • '),
              Text('\$${offer.payPerHour.toStringAsFixed(2)}/hr'),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                onPressed: onEdit,
                tooltip: 'Edit Correction',
              ),
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                size: 20,
              ),
              onPressed: onDelete,
              tooltip: 'Delete Logged Trip',
            ),
          ],
        ),
      ),
    );
  }
}
