import 'package:flutter/material.dart';

/// Shared motion language for the ERES interface.
abstract final class EresMotion {
  static const micro = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 260);
  static const emphasis = Duration(milliseconds: 420);
  static const coreBreath = Duration(milliseconds: 3600);

  static const enterCurve = Curves.easeOutCubic;
  static const exitCurve = Curves.easeInCubic;
  static const springCurve = Curves.easeOutBack;

  static const pageOffset = Offset(0.035, 0);
  static const itemOffset = Offset(0, 0.055);
}

/// One controller drives the entrance of all direct children.
class EresStaggeredColumn extends StatefulWidget {
  const EresStaggeredColumn({
    required this.children,
    super.key,
    this.gap = 0,
    this.duration = const Duration(milliseconds: 760),
    this.stagger = 0.12,
    this.itemDuration = 0.34,
  });

  final List<Widget> children;
  final double gap;
  final Duration duration;
  final double stagger;
  final double itemDuration;

  @override
  State<EresStaggeredColumn> createState() => _EresStaggeredColumnState();
}

class _EresStaggeredColumnState extends State<EresStaggeredColumn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _lastReducedMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      animationBehavior: AnimationBehavior.normal,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (_lastReducedMotion == reduceMotion) return;
    _lastReducedMotion = reduceMotion;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant EresStaggeredColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.children.length; index++) ...[
          if (index > 0 && widget.gap > 0) SizedBox(height: widget.gap),
          _buildItem(index, widget.children[index]),
        ],
      ],
    );
  }

  Widget _buildItem(int index, Widget child) {
    final start = (index * widget.stagger).clamp(0.0, 0.72).toDouble();
    final end =
        (start + widget.itemDuration).clamp(start + 0.01, 1.0).toDouble();
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: EresMotion.enterCurve),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: EresMotion.itemOffset,
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

/// A restrained idle pulse. It never represents microphone or AI activity.
class EresCoreOrb extends StatefulWidget {
  const EresCoreOrb({super.key, this.size = 148});

  final double size;

  @override
  State<EresCoreOrb> createState() => _EresCoreOrbState();
}

class _EresCoreOrbState extends State<EresCoreOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _lastReducedMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: EresMotion.coreBreath,
      animationBehavior: AnimationBehavior.normal,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (_lastReducedMotion == reduceMotion) return;
    _lastReducedMotion = reduceMotion;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return RepaintBoundary(
      child: Semantics(
        image: true,
        label: 'ERES Core. Tinch holat. Mikrofon faol emas.',
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final pulse = _lastReducedMotion == true
                  ? 0.5
                  : Curves.easeInOutSine.transform(_controller.value);
              final scale = 0.965 + (pulse * 0.035);
              final haloOpacity = 0.08 + (pulse * 0.08);

              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: 0.93 + (pulse * 0.08),
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primary.withValues(alpha: haloOpacity),
                      ),
                    ),
                  ),
                  Container(
                    width: widget.size * 0.88,
                    height: widget.size * 0.88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: primary.withValues(alpha: 0.22),
                        width: 1,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: widget.size * 0.72,
                      height: widget.size * 0.72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          center: Alignment(-0.32, -0.38),
                          radius: 0.92,
                          colors: [
                            Color(0xFFFFFFFF),
                            Color(0xFFDDF4FF),
                            Color(0xFF83C9EC),
                            Color(0xFF347FA9),
                            Color(0xFF173C5A),
                          ],
                          stops: [0, 0.2, 0.48, 0.78, 1],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                primary.withValues(alpha: 0.18 + pulse * 0.1),
                            blurRadius: 26 + pulse * 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: widget.size * 0.22,
                          height: widget.size * 0.22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.42),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.72),
                              width: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Adds immediate, low-amplitude press feedback without replacing the child's
/// own InkWell, button semantics, or tap callback.
class EresPressScale extends StatefulWidget {
  const EresPressScale({required this.child, super.key});

  final Widget child;

  @override
  State<EresPressScale> createState() => _EresPressScaleState();
}

class _EresPressScaleState extends State<EresPressScale> {
  bool _pressed = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.of(context).disableAnimations;
  }

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: !_reduceMotion && _pressed ? 0.985 : 1,
        duration: EresMotion.micro,
        curve: EresMotion.springCurve,
        child: widget.child,
      ),
    );
  }
}
