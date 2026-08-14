import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/subscription_tracker.dart';
import '../services/subscription_storage_service.dart';

part 'subscriptions_provider.g.dart';

@riverpod
class SubscriptionTrackers extends _$SubscriptionTrackers {
  final _storage = SubscriptionStorageService();

  @override
  Future<List<SubscriptionTracker>> build() => _storage.load();

  Future<void> add(SubscriptionTracker tracker) async {
    final current = state.value ?? [];
    final updated = [...current, tracker];
    state = AsyncData(updated);
    await _storage.save(updated);
  }

  Future<void> remove(String id) async {
    final current = state.value ?? [];
    final updated = current.where((t) => t.id != id).toList();
    state = AsyncData(updated);
    await _storage.save(updated);
  }

  /// Re-reads the clock so ring progress reflects "now" — call when the
  /// module screen is reopened rather than relying on a background timer.
  void recalculate() {
    final current = state.value;
    if (current != null) state = AsyncData([...current]);
  }
}
