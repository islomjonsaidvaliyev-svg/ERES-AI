import 'package:flutter/material.dart';

/// Shared, accessible motion tokens for the ERES interface.
abstract final class EresMotion {
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration emphasized = Duration(milliseconds: 360);
  static const Duration page = Duration(milliseconds: 300);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve move = Curves.easeInOutCubic;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  static Duration duration(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}

/// Accessible press feedback with focus and disabled states.
class EresPressable extends StatefulWidget {
  const EresPressable({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.pressedScale = 0.975,
    this.duration = EresMotion.fast,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final BorderRadius borderRadius;
  final double pressedScale;
  final Duration duration;
  final String? semanticLabel;

  @override
  State<EresPressable> createState() => _EresPressableState();
}

class _EresPressableState extends State<EresPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.enabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = EresMotion.reduced(context);
    final duration = reduced ? Duration.zero : widget.duration;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (value) {
          if (mounted) setState(() => _focused = value);
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius,
            onTap: _enabled ? widget.onTap : null,
            onHighlightChanged: _enabled ? _setPressed : null,
            child: AnimatedScale(
              scale: _pressed && !reduced ? widget.pressedScale : 1,
              duration: duration,
              curve: EresMotion.exit,
              child: AnimatedContainer(
                duration: duration,
                curve: EresMotion.enter,
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  border: _focused
                      ? Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5)
                      : null,
                ),
                child: AnimatedOpacity(
                  duration: duration,
                  opacity: _enabled ? 1 : 0.48,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fade and subtle vertical entrance for newly revealed content.
class EresReveal extends StatelessWidget {
  const EresReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 12,
    this.duration = EresMotion.emphasized,
  });

  final Widget child;
  final Duration delay;
  final double offsetY;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (EresMotion.reduced(context) || duration == Duration.zero) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration + delay,
      curve: EresMotion.enter,
      child: child,
      builder: (context, value, child) {
        final double progress = delay == Duration.zero
            ? value
            : ((value * (duration + delay).inMicroseconds - delay.inMicroseconds) /
                    duration.inMicroseconds)
                .clamp(0.0, 1.0)
                .toDouble();
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, (1 - progress) * offsetY),
            child: child,
          ),
        );
      },
    );
  }
}

/// A small status pulse that becomes static when reduced motion is requested.
class EresStatusPulse extends StatefulWidget {
  const EresStatusPulse({
    super.key,
    this.color = const Color(0xFF65C99A),
    this.size = 8,
    this.animate = true,
  });

  final Color color;
  final double size;
  final bool animate;

  @override
  State<EresStatusPulse> createState() => _EresStatusPulseState();
}

class _EresStatusPulseState extends State<EresStatusPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );

  void _syncMotion() {
    final shouldAnimate = widget.animate && !EresMotion.reduced(context);
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant EresStatusPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate || EresMotion.reduced(context)) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final scale = 0.82 + (_controller.value * 0.18);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.72 + _controller.value * 0.28),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.18 * _controller.value),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shared page/content transition for AnimatedSwitcher.
Widget eresMotionTransition(Widget child, Animation<double> animation) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: EresMotion.enter,
    reverseCurve: EresMotion.exit,
  );
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.025, 0.012),
        end: Offset.zero,
      ).animate(curved),
      child: child,
    ),
  );
}
