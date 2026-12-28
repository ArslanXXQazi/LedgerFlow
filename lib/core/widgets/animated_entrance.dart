import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Smoothly fades and slides its child upward once when mounted.
class FadeSlideEntrance extends StatefulWidget {
  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 400),
    this.offsetY = 14,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<FadeSlideEntrance> createState() => _FadeSlideEntranceState();
}

class _FadeSlideEntranceState extends State<FadeSlideEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Subtle softly drifting translucent bubbles rendered inside cards.
class FloatingBubblesBackdrop extends StatefulWidget {
  const FloatingBubblesBackdrop({
    super.key,
    required this.color,
    this.phase = 0,
    this.compact = true,
  });

  final Color color;
  final double phase;
  final bool compact;

  @override
  State<FloatingBubblesBackdrop> createState() =>
      _FloatingBubblesBackdropState();
}

class _FloatingBubblesBackdropState extends State<FloatingBubblesBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = (_controller.value * 2 * math.pi) + widget.phase;
          final dx1 = math.sin(t) * 6.0;
          final dy1 = math.cos(t) * 5.0;
          final dx2 = math.cos(t * 0.9) * 5.0;
          final dy2 = math.sin(t * 1.1) * 6.0;
          final dy3 = math.sin(t * 1.4 + 1.0) * 4.0;

          final bigSize = widget.compact ? 86.0 : 120.0;
          final medSize = widget.compact ? 48.0 : 68.0;
          final dotSize = widget.compact ? 18.0 : 24.0;

          return Stack(
            children: [
              Positioned(
                top: (widget.compact ? -28 : -38) + dy1,
                right: (widget.compact ? -24 : -30) + dx1,
                child: _Bubble(
                  size: bigSize,
                  color: widget.color.withValues(alpha: 0.11),
                ),
              ),
              Positioned(
                bottom: (widget.compact ? -18 : -26) + dy2,
                right: (widget.compact ? 20 : 38) + dx2,
                child: _Bubble(
                  size: medSize,
                  color: widget.color.withValues(alpha: 0.08),
                ),
              ),
              Positioned(
                top: (widget.compact ? 28 : 22) + dy3,
                right: (widget.compact ? 46 : 74) - dx2 * 0.5,
                child: _Bubble(
                  size: dotSize,
                  color: widget.color.withValues(alpha: 0.14),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

/// Gentle pulsing status dot used for live backend connection indicators.
class LivePulseDot extends StatefulWidget {
  const LivePulseDot({
    super.key,
    required this.color,
    this.size = 8,
  });

  final Color color;
  final double size;

  @override
  State<LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2.2,
      height: widget.size * 2.2,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final v = _controller.value;
          final ringScale = 1.0 + v * 1.15;
          final ringOpacity = (1.0 - v) * 0.45;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: ringScale,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: ringOpacity),
                  ),
                ),
              ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
