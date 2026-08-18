import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Captures raw microphone input as a stream of normalized samples
/// (-1.0..1.0), for Phase 1's raw-waveform sanity check and later phases'
/// FFT/Doppler analysis.
class SonarListener {
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _subscription;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<Stream<List<double>>> start({int sampleRate = 44100}) async {
    final pcmStream = await _recorder.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
    );

    final controller = StreamController<List<double>>(
      onCancel: () => _subscription?.cancel(),
    );
    _subscription = pcmStream.listen(
      (chunk) => controller.add(_pcm16ToDoubles(chunk)),
      onError: controller.addError,
      onDone: controller.close,
    );
    return controller.stream;
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    await _recorder.stop();
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _recorder.dispose();
  }

  List<double> _pcm16ToDoubles(Uint8List bytes) {
    final byteData = ByteData.sublistView(bytes);
    final sampleCount = bytes.length ~/ 2;
    final samples = List<double>.filled(sampleCount, 0);
    for (var i = 0; i < sampleCount; i++) {
      samples[i] = byteData.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return samples;
  }
}
