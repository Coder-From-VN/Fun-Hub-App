/// A tracked countdown between a start and end date (e.g. a subscription
/// period). Progress is always derived from the current time, never stored,
/// so it's correct whether the app was closed for a minute or a month.
class SubscriptionTracker {
  const SubscriptionTracker({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
  });

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;

  Duration get _totalDuration => endDate.difference(startDate);

  /// 0.0 at [startDate], 1.0 at [endDate] (or beyond), clamped in between.
  double get progress {
    final total = _totalDuration.inSeconds;
    if (total <= 0) return 1;

    final elapsed = DateTime.now().difference(startDate).inSeconds;
    return (elapsed / total).clamp(0, 1).toDouble();
  }

  bool get isExpired => DateTime.now().isAfter(endDate);

  int get daysRemaining {
    final remaining = endDate.difference(DateTime.now()).inDays;
    return remaining < 0 ? 0 : remaining;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
  };

  factory SubscriptionTracker.fromJson(Map<String, dynamic> json) {
    return SubscriptionTracker(
      id: json['id'] as String,
      name: json['name'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
    );
  }
}
