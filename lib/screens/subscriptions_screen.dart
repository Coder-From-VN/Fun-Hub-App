import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/subscription_tracker.dart';
import '../state/subscriptions_provider.dart';
import '../widgets/subscription_ring_card.dart';

/// First real module: tracks countdowns (subscriptions, trials, etc.) with
/// a name, start date, end date, and a ring showing % elapsed. Progress is
/// recomputed from the system clock each time this screen is opened — no
/// background timer or OS-level widget yet, see splash/home module notes.
class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  @override
  void initState() {
    super.initState();
    // Recompute progress against "now" once, when the module is opened —
    // not on every build, which would loop (state change -> rebuild -> ...).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(subscriptionTrackersProvider.notifier).recalculate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final trackersAsync = ref.watch(subscriptionTrackersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Countdown')),
      body: trackersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Failed to load: $error')),
        data: (trackers) {
          if (trackers.isEmpty) {
            return const Center(child: Text('No subscriptions tracked yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: trackers.length,
            itemBuilder: (context, index) {
              final tracker = trackers[index];
              return SubscriptionRingCard(
                tracker: tracker,
                onDelete: () => ref.read(subscriptionTrackersProvider.notifier).remove(tracker.id),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    var startDate = DateTime.now();
    var endDate = DateTime.now().add(const Duration(days: 30));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('New subscription'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 16),
                  _DatePickerRow(
                    label: 'Start',
                    date: startDate,
                    onPick: (picked) => setState(() => startDate = picked),
                  ),
                  _DatePickerRow(
                    label: 'End',
                    date: endDate,
                    onPick: (picked) => setState(() => endDate = picked),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;

                    ref.read(subscriptionTrackersProvider.notifier).add(
                      SubscriptionTracker(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        name: name,
                        startDate: startDate,
                        endDate: endDate,
                      ),
                    );
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _DatePickerRow extends StatelessWidget {
  const _DatePickerRow({required this.label, required this.date, required this.onPick});

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text('$label: ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}')),
        TextButton(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked != null) onPick(picked);
          },
          child: const Text('Pick'),
        ),
      ],
    );
  }
}
