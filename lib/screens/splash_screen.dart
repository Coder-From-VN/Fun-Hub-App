import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum _ScramblePhase { scrambling, standingBy, complete }

const _ledRed = Color(0xFFE10600);

/// One-time animated splash, styled after the Kamen Rider Faiz Driver's
/// digital readout — a stylistic homage, not a pixel-accurate reproduction.
/// Purely cosmetic: hands off to Home unconditionally, no auth involved.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _settledCode = '666';
  static const _scrambleDuration = Duration(milliseconds: 1200);
  static const _standingByDuration = Duration(milliseconds: 800);
  static const _completeDuration = Duration(milliseconds: 600);

  final _random = Random();
  _ScramblePhase _phase = _ScramblePhase.scrambling;
  String _digits = '000';
  Timer? _scrambleTimer;
  Timer? _phaseTimer;

  @override
  void initState() {
    super.initState();
    _startScrambling();
  }

  void _startScrambling() {
    _scrambleTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() => _digits = List.generate(3, (_) => _random.nextInt(10)).join());
    });
    _phaseTimer = Timer(_scrambleDuration, _enterStandingBy);
  }

  void _enterStandingBy() {
    _scrambleTimer?.cancel();
    setState(() {
      _digits = _settledCode;
      _phase = _ScramblePhase.standingBy;
    });
    _phaseTimer = Timer(_standingByDuration, _enterComplete);
  }

  void _enterComplete() {
    setState(() => _phase = _ScramblePhase.complete);
    _phaseTimer = Timer(_completeDuration, _finish);
  }

  void _finish() {
    if (mounted) context.go('/home');
  }

  void _skip() {
    _scrambleTimer?.cancel();
    _phaseTimer?.cancel();
    if (_phase == _ScramblePhase.complete) {
      _finish();
    } else {
      _enterComplete();
    }
  }

  @override
  void dispose() {
    _scrambleTimer?.cancel();
    _phaseTimer?.cancel();
    super.dispose();
  }

  String get _statusText => switch (_phase) {
    _ScramblePhase.scrambling => '',
    _ScramblePhase.standingBy => 'STANDING BY',
    _ScramblePhase.complete => 'COMPLETE',
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _skip,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Text('888', style: _digitStyle(_ledRed.withValues(alpha: 0.08))),
                  Text(_digits, style: _digitStyle(_ledRed)),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 32,
                child: Text(
                  _statusText,
                  style: const TextStyle(
                    color: _ledRed,
                    fontFamily: 'monospace',
                    fontSize: 20,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _digitStyle(Color color) {
    return TextStyle(
      color: color,
      fontFamily: 'monospace',
      fontSize: 72,
      fontWeight: FontWeight.bold,
      letterSpacing: 12,
      shadows: [Shadow(color: color, blurRadius: 24)],
    );
  }
}
