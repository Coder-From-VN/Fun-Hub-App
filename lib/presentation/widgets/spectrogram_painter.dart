import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Scrolling waterfall spectrogram of the frequency band around the emitted
/// sonar tone. Each column is one FFT frame (oldest on the left, newest on
/// the right); each row is a frequency bin; color encodes magnitude,
/// normalized against the loudest bin currently on screen so it stays
/// readable regardless of device mic gain.
class SpectrogramPainter extends CustomPainter {
  const SpectrogramPainter(this.frames);

  final List<List<double>> frames;

  @override
  void paint(Canvas canvas, Size size) {
    if (frames.isEmpty) return;
    final binCount = frames.first.length;
    if (binCount == 0) return;

    var maxMagnitude = 1e-9;
    for (final frame in frames) {
      for (final v in frame) {
        if (v > maxMagnitude) maxMagnitude = v;
      }
    }

    final colWidth = size.width / frames.length;
    final rowHeight = size.height / binCount;
    final paint = Paint();

    for (var col = 0; col < frames.length; col++) {
      final frame = frames[col];
      for (var row = 0; row < binCount; row++) {
        final intensity = (frame[row] / maxMagnitude).clamp(0.0, 1.0);
        paint.color = _heatColor(intensity);
        canvas.drawRect(
          Rect.fromLTWH(
            col * colWidth,
            size.height - (row + 1) * rowHeight,
            colWidth + 0.5,
            rowHeight + 0.5,
          ),
          paint,
        );
      }
    }
  }

  Color _heatColor(double t) {
    final hue = (1 - t) * 240; // 240=blue (quiet) -> 0=red (loud)
    return HSVColor.fromAHSV(1, hue, 1, math.min(1, 0.3 + t)).toColor();
  }

  @override
  bool shouldRepaint(covariant SpectrogramPainter oldDelegate) => oldDelegate.frames != frames;
}
