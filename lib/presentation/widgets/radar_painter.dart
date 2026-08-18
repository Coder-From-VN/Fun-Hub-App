import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A motion event rendered as a blip on the radar face.
///
/// [angle] is just wherever the sweep happened to be pointing at the
/// moment motion was detected, not a real bearing — a single mic has no
/// directionality. [distanceFraction] is a fixed placeholder (0..1 of the
/// radius); real distance estimation is Phase 5, not implemented yet.
class RadarBlip {
  const RadarBlip({required this.angle, required this.distanceFraction, required this.age});

  final double angle;
  final double distanceFraction;

  /// 0 = just appeared, 1 = fully faded.
  final double age;
}

/// Classic radar-style face: range rings, crosshairs, a continuously
/// rotating sweep with a fading trail, and blips marking recent motion
/// events.
class RadarPainter extends CustomPainter {
  const RadarPainter({required this.sweepAngle, required this.blips, required this.isActive});

  /// Current sweep angle in radians, 0 = 12 o'clock, increasing clockwise.
  final double sweepAngle;
  final List<RadarBlip> blips;
  final bool isActive;

  static const _trailSpan = math.pi / 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 4;
    final themeColor = isActive ? Colors.redAccent : Colors.greenAccent;

    final ringPaint = Paint()
      ..color = themeColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 3, ringPaint);
    }
    canvas.drawLine(center - Offset(radius, 0), center + Offset(radius, 0), ringPaint);
    canvas.drawLine(center - Offset(0, radius), center + Offset(0, radius), ringPaint);

    final sweepGradient = SweepGradient(
      colors: [themeColor.withValues(alpha: 0), themeColor.withValues(alpha: 0.55)],
      transform: GradientRotation(sweepAngle - _trailSpan - math.pi / 2),
      stops: const [0, 1],
    );
    final sweepPaint = Paint()
      ..shader = sweepGradient.createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      sweepAngle - _trailSpan - math.pi / 2,
      _trailSpan,
      true,
      sweepPaint,
    );

    final sweepLinePaint = Paint()
      ..color = themeColor
      ..strokeWidth = 2;
    final lineEnd = center + Offset.fromDirection(sweepAngle - math.pi / 2, radius);
    canvas.drawLine(center, lineEnd, sweepLinePaint);

    for (final blip in blips) {
      final pos = center + Offset.fromDirection(blip.angle - math.pi / 2, radius * blip.distanceFraction);
      final blipPaint = Paint()..color = Colors.redAccent.withValues(alpha: (1 - blip.age).clamp(0.0, 1.0));
      canvas.drawCircle(pos, 5, blipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) =>
      oldDelegate.sweepAngle != sweepAngle || oldDelegate.blips != blips || oldDelegate.isActive != isActive;
}
