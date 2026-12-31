import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/eres_colors.dart';
import 'eres_core_visual.dart';
import 'eres_motion.dart';

/// Lightweight, state-aware Flutter fallback shown while the authored Rive
/// asset is unavailable, loading, or disabled by the system motion setting.
class EresCoreFallback extends StatefulWidget {
  const EresCoreFallback({
    super.key,
    required this.state,
    this.size = 270,
  });

  final EresCoreState state;
  final double size;

  @override
  State<EresCoreFallback> createState() => _EresCoreFallbackState();
}

class _EresCoreFallbackState extends State<EresCoreFallback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5600),
  );

  bool get _shouldAnimate =>
      widget.state != EresCoreState.paused && !EresMotion.reduced(context);

  void _syncAnimation() {
    if (_shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!_shouldAnimate && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant EresCoreFallback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _accent => switch (widget.state) {
        EresCoreState.success => EresColors.success,
        EresCoreState.error => EresColors.coralRed,
        EresCoreState.paused => EresColors.neutralStone,
        EresCoreState.idle ||
        EresCoreState.listening ||
        EresCoreState.thinking ||
        EresCoreState.working =>
          EresColors.electricViolet,
      };

  @override
  Widget build(BuildContext context) {
    final reduced = EresMotion.reduced(context);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final phase = reduced || widget.state == EresCoreState.paused
              ? 0.0
              : _controller.value;
          final speed = switch (widget.state) {
            EresCoreState.idle => 0.55,
            EresCoreState.listening => 1.15,
            EresCoreState.thinking => 1.65,
            EresCoreState.working => 1.35,
            EresCoreState.success => 0.8,
            EresCoreState.error => 1.0,
            EresCoreState.paused => 0.0,
          };
          final angle = phase * math.pi * 2 * speed;
          final pulse = reduced
              ? 1.0
              : 1 + math.sin(angle * 2) * _pulseAmount;

          return Stack(
            alignment: Alignment.center,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _EresCoreFallbackPainter(
                    angle: angle,
                    accent: _accent,
                    state: widget.state,
                    reducedMotion: reduced,
                  ),
                ),
              ),
              Transform.scale(
                scale: pulse,
                child: Container(
                  width: widget.size * 0.405,
                  height: widget.size * 0.405,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.28, -0.32),
                      colors: [
                        EresColors.pureWhite,
                        _accent,
                        EresColors.deepIndigoViolet,
                        EresColors.obsidianBlack,
                      ],
                      stops: const [0, 0.28, 0.72, 1],
                    ),
                    border: Border.all(
                      color: _accent.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.24),
                        blurRadius: 30,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    _stateIcon,
                    color: EresColors.pureWhite,
                    size: widget.size * 0.13,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  double get _pulseAmount => switch (widget.state) {
        EresCoreState.idle => 0.018,
        EresCoreState.listening => 0.045,
        EresCoreState.thinking => 0.032,
        EresCoreState.working => 0.026,
        EresCoreState.success => 0.015,
        EresCoreState.error => 0.008,
        EresCoreState.paused => 0,
      };

  IconData get _stateIcon => switch (widget.state) {
        EresCoreState.idle => Icons.auto_awesome_rounded,
        EresCoreState.listening => Icons.graphic_eq_rounded,
        EresCoreState.thinking => Icons.psychology_alt_rounded,
        EresCoreState.working => Icons.bolt_rounded,
        EresCoreState.success => Icons.check_rounded,
        EresCoreState.error => Icons.priority_high_rounded,
        EresCoreState.paused => Icons.pause_rounded,
      };
}

class _EresCoreFallbackPainter extends CustomPainter {
  const _EresCoreFallbackPainter({
    required this.angle,
    required this.accent,
    required this.state,
    required this.reducedMotion,
  });

  final double angle;
  final Color accent;
  final EresCoreState state;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final unit = size.shortestSide / 270;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 3; i++) {
      final radius = (78 + i * 19).toDouble() * unit;
      final opacity = 0.28 - i * 0.055;
      ringPaint
        ..strokeWidth = (i == 0 ? 1.7 : 1.1) * unit
        ..color = accent.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, ringPaint);
    }

    final arcRect = Rect.fromCircle(center: center, radius: 105 * unit);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * unit
      ..strokeCap = StrokeCap.round
      ..color = accent.withValues(alpha: 0.9);
    final arcStart = reducedMotion ? -0.9 : angle - 0.9;
    canvas.drawArc(arcRect, arcStart, 1.35, false, arcPaint);

    final secondaryArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * unit
      ..strokeCap = StrokeCap.round
      ..color = EresColors.neonMagenta.withValues(alpha: 0.48);
    canvas.drawArc(
      arcRect.deflate(13 * unit),
      reducedMotion ? 1.7 : -angle * 0.72 + 1.7,
      0.72,
      false,
      secondaryArc,
    );

    final particlePaint = Paint()..color = accent.withValues(alpha: 0.88);
    for (var i = 0; i < 8; i++) {
      final orbitAngle = (reducedMotion ? 0 : angle * 0.42) +
          i * math.pi * 2 / 8;
      final radius = (112 + math.sin(orbitAngle * 2) * 3) * unit;
      final point = center +
          Offset(math.cos(orbitAngle) * radius, math.sin(orbitAngle) * radius);
      canvas.drawCircle(
        point,
        (i.isEven ? 2.8 : 1.7) * unit,
        particlePaint,
      );
    }

    if (state == EresCoreState.listening) {
      final wavePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * unit
        ..color = accent.withValues(alpha: 0.24);
      for (var i = 0; i < 2; i++) {
        final radius = (124 + i * 7) * unit;
        canvas.drawCircle(center, radius, wavePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EresCoreFallbackPainter oldDelegate) =>
      oldDelegate.angle != angle ||
      oldDelegate.accent != accent ||
      oldDelegate.state != state ||
      oldDelegate.reducedMotion != reducedMotion;
}
