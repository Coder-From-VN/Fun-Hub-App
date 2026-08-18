import 'dart:collection';
import 'dart:math' as math;

/// Watches the sonar spread-energy signal (see [SonarSpectrum.spreadEnergyRatio])
/// over time and flags motion when a new sample deviates too far from its
/// own recent moving average/variance — a simple rolling z-score anomaly
/// check, since the "quiet room" baseline itself varies by device/environment
/// rather than being a fixed number.
///
/// Debounced: once triggered, motion stays reported as active for
/// [holdDuration] even if the very next sample is quiet again, so the UI
/// doesn't flicker on brief noise blips.
class MotionDetector {
  MotionDetector({
    this.windowSize = 20,
    this.thresholdStdDevs = 2.5,
    this.holdDuration = const Duration(seconds: 2),
  });

  /// How many recent samples make up the moving average/variance window.
  /// At one FFT frame per ~46ms (4096-sample window, 50% overlap, 44.1kHz),
  /// 20 samples covers roughly the last second.
  final int windowSize;

  /// A sample counts as an anomaly when it's more than this many standard
  /// deviations away from the window's moving average.
  final double thresholdStdDevs;

  /// Minimum time motion stays reported as "active" after the last anomaly.
  final Duration holdDuration;

  final Queue<double> _history = Queue<double>();
  DateTime? _lastAnomalyAt;

  /// Feeds one new spread-energy-ratio sample in. Returns whether motion
  /// should currently be reported as active (post-debounce).
  bool addSample(double spreadEnergyRatio, {DateTime? now}) {
    now ??= DateTime.now();

    if (_history.length >= 3) {
      final avg = _average(_history);
      final stdDev = _stdDev(_history, avg);
      final deviation = (spreadEnergyRatio - avg).abs();
      if (stdDev > 1e-9 && deviation > thresholdStdDevs * stdDev) {
        _lastAnomalyAt = now;
      }
    }

    _history.addLast(spreadEnergyRatio);
    if (_history.length > windowSize) _history.removeFirst();

    final lastAnomalyAt = _lastAnomalyAt;
    return lastAnomalyAt != null && now.difference(lastAnomalyAt) <= holdDuration;
  }

  double _average(Iterable<double> values) => values.reduce((a, b) => a + b) / values.length;

  double _stdDev(Iterable<double> values, double avg) {
    final variance = values.map((v) => (v - avg) * (v - avg)).reduce((a, b) => a + b) / values.length;
    return math.sqrt(variance);
  }
}
