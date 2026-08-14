import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/subscription_tracker.dart';

/// Local persistence for subscription trackers. No backend involved yet —
/// this is purely on-device storage, consistent with the "shell UI first"
/// phase where FunHub.Api integration hasn't started.
class SubscriptionStorageService {
  static const _storageKey = 'subscription_trackers';

  Future<List<SubscriptionTracker>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => SubscriptionTracker.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<SubscriptionTracker> trackers) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(trackers.map((t) => t.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
