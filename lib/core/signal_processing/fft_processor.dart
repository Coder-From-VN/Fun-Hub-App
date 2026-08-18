import 'package:fftea/fftea.dart';

/// One FFT window's worth of spectrum data, cropped to the band around the
/// emitted sonar frequency.
class SonarSpectrum {
  const SonarSpectrum({
    required this.targetAmplitude,
    required this.magnitudesAroundTarget,
    required this.centerBinOffset,
  });

  /// Magnitude at the exact emitted frequency's bin.
  final double targetAmplitude;

  /// Magnitudes for the bins spanning [targetFrequencyHz] ± spreadHz,
  /// ordered lowest frequency first — this is what gets rendered as one
  /// spectrogram column.
  final List<double> magnitudesAroundTarget;

  /// Index within [magnitudesAroundTarget] of the exact emitted frequency.
  final int centerBinOffset;

  /// Fraction (0..1) of the band's energy that has spread away from the
  /// emitted tone's own bin (±1 bin guard) into neighboring sidebands.
  /// Reflections off a moving object smear the tone across nearby
  /// frequencies (the Doppler effect), so this ratio is the raw signal
  /// the motion detector watches for anomalies in.
  double get spreadEnergyRatio {
    var totalEnergy = 0.0;
    var coreEnergy = 0.0;
    for (var i = 0; i < magnitudesAroundTarget.length; i++) {
      final energy = magnitudesAroundTarget[i] * magnitudesAroundTarget[i];
      totalEnergy += energy;
      if ((i - centerBinOffset).abs() <= 1) coreEnergy += energy;
    }
    if (totalEnergy <= 0) return 0;
    return (totalEnergy - coreEnergy) / totalEnergy;
  }
}

/// Converts a stream of raw mic samples into a running series of
/// [SonarSpectrum]s via a windowed FFT (STFT), so motion can eventually be
/// read off as amplitude/frequency shift around the emitted tone instead of
/// raw waveform noise.
class FftProcessor {
  FftProcessor({
    required this.sampleRate,
    required this.targetFrequencyHz,
    this.windowSize = 4096,
    this.spreadHz = 100,
  }) : _stft = STFT(windowSize, Window.hanning(windowSize)) {
    final binWidth = sampleRate / windowSize;
    _targetBin = (targetFrequencyHz / binWidth).round();
    _spreadBins = (spreadHz / binWidth).ceil();
  }

  final int sampleRate;
  final double targetFrequencyHz;
  final int windowSize;
  final double spreadHz;

  final STFT _stft;
  late final int _targetBin;
  late final int _spreadBins;

  /// Feeds new raw mic samples in. Internally buffers partial windows;
  /// invokes [onSpectrum] once per completed FFT window (50% overlap, for a
  /// smoother spectrogram than back-to-back non-overlapping windows).
  void addSamples(List<double> samples, void Function(SonarSpectrum) onSpectrum) {
    _stft.stream(samples, (chunk) {
      final magnitudes = chunk.discardConjugates().magnitudes();
      final maxBin = magnitudes.length - 1;
      final lo = (_targetBin - _spreadBins).clamp(0, maxBin);
      final hi = (_targetBin + _spreadBins).clamp(0, maxBin);
      onSpectrum(
        SonarSpectrum(
          targetAmplitude: magnitudes[_targetBin.clamp(0, maxBin)],
          magnitudesAroundTarget: magnitudes.sublist(lo, hi + 1),
          centerBinOffset: _targetBin - lo,
        ),
      );
    }, windowSize ~/ 2);
  }
}
