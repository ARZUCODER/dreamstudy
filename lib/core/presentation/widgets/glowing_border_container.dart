import 'package:flutter/material.dart';
import '../painters/glow_painter.dart';

class GlowingBorderContainer extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final Duration animationDuration;

  const GlowingBorderContainer({
    super.key,
    required this.child,
    this.borderRadius = 12.0,
    this.animationDuration = const Duration(seconds: 4),
  });

  @override
  State<GlowingBorderContainer> createState() => _GlowingBorderContainerState();
}

class _GlowingBorderContainerState extends State<GlowingBorderContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: GlowPainter(
            animationValue: _controller.value,
            borderRadius: widget.borderRadius,
            strokeWidth: 2.0,
          ),
          child: widget.child,
        );
      },
    );
  }
}