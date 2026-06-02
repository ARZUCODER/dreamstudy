import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/presentation/painters/glow_painter.dart';
import '../../../../core/providers/animation_provider.dart';

class GlowingAiButton extends ConsumerStatefulWidget {
  final VoidCallback onPressed;
  const GlowingAiButton({super.key, required this.onPressed});

  @override
  ConsumerState<GlowingAiButton> createState() => _GlowingAiButtonState();
}

class _GlowingAiButtonState extends ConsumerState<GlowingAiButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAnimEnabled = ref.watch(animationProvider);

    const double buttonHeight = 55.0;
    final borderRadius = BorderRadius.circular(16);

    final buttonContent = Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: widget.onPressed,
        borderRadius: borderRadius,
        child: Container(
          height: buttonHeight,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              const Icon(
                Icons.psychology_rounded,
                color: Color(0xFF818CF8),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                "AI Yordami",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!isAnimEnabled) {
      return Container(
        height: buttonHeight,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          color: const Color(0xFF1E293B),
          border: Border.all(color: const Color(0xFF818CF8).withOpacity(0.5), width: 1.5),
        ),
        child: buttonContent,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: GlowPainter(
              animationValue: _controller.value,
              borderRadius: 16.0,
              strokeWidth: 2.0,
              colors: const [Color(0xFF818CF8), Color(0xFF38BDF8), Color(0xFF818CF8)]
          ),
          child: Container(
            height: buttonHeight,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: const Color(0xFF1E293B).withOpacity(0.8),
            ),
            child: buttonContent,
          ),
        );
      },
    );
  }
}