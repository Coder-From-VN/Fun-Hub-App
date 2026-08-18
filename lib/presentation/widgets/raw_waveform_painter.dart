import 'package:flutter/material.dart';

/// Plots the most recent raw mic samples as a simple oscilloscope-style
/// trace. Phase 1 only needs this to confirm audio is actually arriving —
/// the real spectrogram/radar visuals come in later phases.
class RawWaveformPainter extends CustomPainter {
  const RawWaveformPainter(this.samples);

  final List<double> samples;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final axisPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), axisPaint);

    if (samples.length < 2) return;

    final wavePaint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    final stepX = size.width / (samples.length - 1);
    for (var i = 0; i < samples.length; i++) {
      final x = i * stepX;
      final y = midY - samples[i].clamp(-1.0, 1.0) * midY;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant RawWaveformPainter oldDelegate) => oldDelegate.samples != samples;
}
