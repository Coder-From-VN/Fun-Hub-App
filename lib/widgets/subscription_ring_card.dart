import 'package:flutter/material.dart';

import '../models/subscription_tracker.dart';

class SubscriptionRingCard extends StatelessWidget {
  const SubscriptionRingCard({super.key, required this.tracker, this.onDelete});

  final SubscriptionTracker tracker;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final percent = (tracker.progress * 100).round();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: tracker.progress,
                    strokeWidth: 5,
                    backgroundColor: Colors.grey.shade300,
                    color: tracker.isExpired ? Colors.red : Colors.green,
                  ),
                  Text('$percent%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tracker.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(tracker.startDate)} → ${_formatDate(tracker.endDate)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    tracker.isExpired ? 'Expired' : '${tracker.daysRemaining} days left',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(icon: const Icon(Icons.delete_outline), onPressed: onDelete),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
