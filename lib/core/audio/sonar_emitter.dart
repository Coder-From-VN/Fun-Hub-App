import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

/// Emits a continuous ultrasonic sine tone through the device speaker.
///
/// The tone is synthesized directly as a 16-bit PCM WAV buffer (no asset
/// file) so the exact emission frequency is controllable in code. The
/// buffer length is chosen as an exact integer number of wave cycles, so
/// looping it produces zero phase discontinuity (no audible/spectral click
/// at the loop boundary, which would otherwise pollute the FFT in Phase 2).
class SonarEmitter {
  SonarEmitter({this.frequencyHz = 19000, this.sampleRate = 44100});

  final double frequencyHz;
  final int sampleRate;

  final AudioPlayer _player = AudioPlayer();

  bool get isEmitting => _player.state == PlayerState.playing;

  Future<void> start() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(BytesSource(_generateLoopableToneWav()));
  }

  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();

  /// Builds a WAV buffer covering exactly [cycles] periods of the sine wave,
  /// so `sampleCount = cycles * sampleRate / frequencyHz` lands on a whole
  /// sample and the waveform ends exactly where it began.
  Uint8List _generateLoopableToneWav({int cycles = 1900}) {
    final sampleCount = (cycles * sampleRate / frequencyHz).round();
    final pcm = Int16List(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      final phase = 2 * math.pi * frequencyHz * i / sampleRate;
      pcm[i] = (math.sin(phase) * 32767).round().clamp(-32768, 32767);
    }
    return _wrapAsWav(pcm, sampleRate);
  }

  Uint8List _wrapAsWav(Int16List pcm, int sampleRate) {
    const bitsPerSample = 16;
    const numChannels = 1;
    final dataLength = pcm.lengthInBytes;
    final byteRate = sampleRate * numChannels * bitsPerSample ~/ 8;
    final blockAlign = numChannels * bitsPerSample ~/ 8;

    final header = ByteData(44);
    header.setUint8(0, 0x52); // 'R'
    header.setUint8(1, 0x49); // 'I'
    header.setUint8(2, 0x46); // 'F'
    header.setUint8(3, 0x46); // 'F'
    header.setUint32(4, 36 + dataLength, Endian.little);
    header.setUint8(8, 0x57); // 'W'
    header.setUint8(9, 0x41); // 'A'
    header.setUint8(10, 0x56); // 'V'
    header.setUint8(11, 0x45); // 'E'
    header.setUint8(12, 0x66); // 'f'
    header.setUint8(13, 0x6d); // 'm'
    header.setUint8(14, 0x74); // 't'
    header.setUint8(15, 0x20); // ' '
    header.setUint32(16, 16, Endian.little); // fmt chunk size
    header.setUint16(20, 1, Endian.little); // PCM format
    header.setUint16(22, numChannels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, bitsPerSample, Endian.little);
    header.setUint8(36, 0x64); // 'd'
    header.setUint8(37, 0x61); // 'a'
    header.setUint8(38, 0x74); // 't'
    header.setUint8(39, 0x61); // 'a'
    header.setUint32(40, dataLength, Endian.little);

    final wav = BytesBuilder();
    wav.add(header.buffer.asUint8List());
    wav.add(pcm.buffer.asUint8List());
    return wav.toBytes();
  }
}
