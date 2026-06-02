import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/presentation/painters/glow_painter.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../../core/providers/dnd_provider.dart';

class GlowingChip extends ConsumerStatefulWidget {
  final String text;
  const GlowingChip({super.key, required this.text});

  @override
  ConsumerState<GlowingChip> createState() => _GlowingChipState();
}

class _GlowingChipState extends ConsumerState<GlowingChip> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAnimEnabled = ref.watch(animationProvider);
    final shimmerStyle = ref.watch(dynamicShimmerProvider); // 30 sek taymer

    // Ranglar to'plami
    final aiColors = const [Color(0xFF7DD3FC), Color(0xFF38BDF8), Colors.white, Color(0xFF818CF8), Color(0xFF7DD3FC)];
    final videoColors = const [Color(0xFF7DD3FC), Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Color(0xFF7DD3FC)];

    Widget textWidget = Text(
      widget.text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Color(0xFF7DD3FC), fontWeight: FontWeight.bold, fontSize: 13),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );

    // Agar animatsiya yoniq bo'lsa, shimmer qo'shamiz
    if (isAnimEnabled) {
      textWidget = textWidget.animate(onPlay: (c) => c.repeat()).shimmer(
        duration: const Duration(seconds: 3),
        colors: shimmerStyle == LogoAnimationStyle.aiThinking ? aiColors : videoColors,
      );
    }

    final innerContainer = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF38BDF8).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: textWidget,
    );

    if (!isAnimEnabled) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5), width: 1.5),
        ),
        child: innerContainer,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: GlowPainter(
              animationValue: _controller.value,
              borderRadius: 20.0,
              strokeWidth: 1.5,
              colors: const [Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFF38BDF8)]
          ),
          child: innerContainer,
        );
      },
    );
  }
}