import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/audio/sonar_emitter.dart';
import '../../core/audio/sonar_listener.dart';
import '../../core/signal_processing/fft_processor.dart';
import '../../core/signal_processing/motion_detector.dart';
import '../widgets/radar_painter.dart';
import '../widgets/raw_waveform_painter.dart';
import '../widgets/spectrogram_painter.dart';

class _RadarEvent {
  const _RadarEvent({required this.time, required this.angle});

  final DateTime time;
  final double angle;
}

/// Phases 1-4: audio pipeline, FFT spectrum around the emitted tone,
/// debounced motion detection off the spread-energy signal, and the radar
/// sweep UI on top of it. Raw waveform/spectrogram stay available under
/// "Diagnostics" for debugging the signal itself.
class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> with SingleTickerProviderStateMixin {
  static const _sampleRate = 44100;
  static const _maxSpectrogramColumns = 100;
  static const _maxEvents = 20;
  static const _blipFadeDuration = Duration(seconds: 3);

  final _emitter = SonarEmitter(sampleRate: _sampleRate);
  final _listener = SonarListener();
  late final _fftProcessor = FftProcessor(
    sampleRate: _sampleRate,
    targetFrequencyHz: _emitter.frequencyHz,
  );
  final _motionDetector = MotionDetector();
  late final AnimationController _sweepController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  bool _isRunning = false;
  String _status = 'Idle';
  List<double> _latestSamples = const [];
  final List<List<double>> _spectrogramFrames = [];
  double _targetAmplitude = 0;
  bool _motionDetected = false;
  final List<_RadarEvent> _events = [];

  List<RadarBlip> get _activeBlips {
    final now = DateTime.now();
    return _events
        .where((e) => now.difference(e.time) < _blipFadeDuration)
        .map(
          (e) => RadarBlip(
            angle: e.angle,
            distanceFraction: 0.7,
            age: now.difference(e.time).inMilliseconds / _blipFadeDuration.inMilliseconds,
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    _sweepController.dispose();
    _listener.dispose();
    _emitter.dispose();
    super.dispose();
  }

  Future<void> _togglePipeline() async {
    if (_isRunning) {
      await _stop();
    } else {
      await _start();
    }
  }

  Future<void> _start() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      setState(() => _status = 'Microphone permission denied');
      return;
    }

    await _emitter.start();
    final stream = await _listener.start(sampleRate: _sampleRate);
    stream.listen((samples) {
      if (!mounted) return;
      _fftProcessor.addSamples(samples, (spectrum) {
        if (!mounted) return;
        final motionDetected = _motionDetector.addSample(spectrum.spreadEnergyRatio);
        final isRisingEdge = motionDetected && !_motionDetected;
        setState(() {
          _targetAmplitude = spectrum.targetAmplitude;
          _motionDetected = motionDetected;
          if (isRisingEdge) {
            _events.insert(0, _RadarEvent(time: DateTime.now(), angle: _sweepController.value * 2 * math.pi));
            if (_events.length > _maxEvents) _events.removeLast();
          }
          _spectrogramFrames.add(spectrum.magnitudesAroundTarget);
          if (_spectrogramFrames.length > _maxSpectrogramColumns) {
            _spectrogramFrames.removeAt(0);
          }
        });
      });
      setState(() => _latestSamples = samples);
    });

    setState(() {
      _isRunning = true;
      _status = 'Emitting ${_emitter.frequencyHz.toStringAsFixed(0)}Hz + listening';
    });
  }

  Future<void> _stop() async {
    await _listener.stop();
    await _emitter.stop();
    setState(() {
      _isRunning = false;
      _status = 'Idle';
      _latestSamples = const [];
      _spectrogramFrames.clear();
      _targetAmplitude = 0;
      _motionDetected = false;
    });
  }

  String _formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    final s = time.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Widget _buildStatusBadge() {
    final color = _motionDetected ? Colors.red : Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(
            _motionDetected ? 'MOTION DETECTED' : 'QUIET',
            style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Motion Radar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(_status, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            _buildStatusBadge(),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: AnimatedBuilder(
                animation: _sweepController,
                builder: (context, _) => CustomPaint(
                  painter: RadarPainter(
                    sweepAngle: _sweepController.value * 2 * math.pi,
                    blips: _activeBlips,
                    isActive: _motionDetected,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _togglePipeline,
              icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
              label: Text(_isRunning ? 'Stop' : 'Start pipeline'),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Recent motion events', style: Theme.of(context).textTheme.titleSmall),
            ),
            const SizedBox(height: 8),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _events.isEmpty
                  ? const Center(child: Text('No motion detected yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: _events.length,
                      itemBuilder: (context, index) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.radar, size: 18, color: Colors.red),
                        title: Text('Motion detected at ${_formatTime(_events[index].time)}'),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              title: const Text('Diagnostics'),
              subtitle: const Text('Raw waveform, spectrogram, target amplitude'),
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                  child: CustomPaint(painter: RawWaveformPainter(_latestSamples)),
                ),
                const SizedBox(height: 16),
                Text(
                  'Target (${_emitter.frequencyHz.toStringAsFixed(0)}Hz) amplitude: ${_targetAmplitude.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CustomPaint(painter: SpectrogramPainter(_spectrogramFrames)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
