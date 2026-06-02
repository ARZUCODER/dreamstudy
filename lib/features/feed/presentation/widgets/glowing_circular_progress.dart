import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/presentation/painters/glow_painter.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../../core/providers/idle_provider.dart';
import '../../../../core/providers/dnd_provider.dart';

class GlowingCircularProgress extends ConsumerStatefulWidget {
  final double progress;
  final String centerText;
  final int correctCount;
  final int incorrectCount;

  const GlowingCircularProgress({
    super.key,
    required this.progress,
    required this.centerText,
    required this.correctCount,
    required this.incorrectCount,
  });

  @override
  ConsumerState<GlowingCircularProgress> createState() => _GlowingCircularProgressState();
}

class _GlowingCircularProgressState extends ConsumerState<GlowingCircularProgress> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final shimmerStyle = ref.watch(dynamicShimmerProvider);

    if ((isIdle || !isAnimEnabled) && _controller.isAnimating) {
      _controller.stop();
    } else if (!isIdle && isAnimEnabled && !_controller.isAnimating) {
      _controller.repeat();
    }

    const double height = 30.0;
    const double borderRadius = 15.0;

    // Progress uchun Fan nomiga TESKARI animatsiya ishlatamiz (xilma-xillik uchun)
    final isVideoStyle = shimmerStyle == LogoAnimationStyle.aiThinking;

    final aiColors = const [Colors.white, Color(0xFF38BDF8), Colors.white, Color(0xFF818CF8), Colors.white];
    final videoColors = const [Colors.white, Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Colors.white];

    Widget centerTextWidget = Text(
      widget.centerText,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: 11,
        color: Colors.white,
      ),
    );

    if (isAnimEnabled && !isIdle) {
      centerTextWidget = centerTextWidget.animate(onPlay: (c) => c.repeat()).shimmer(
        duration: const Duration(seconds: 3),
        colors: isVideoStyle ? videoColors : aiColors,
      );
    }

    final progressBody = Container(
      height: height,
      width: 100.0,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.5),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children:[
          Positioned.fill(
            child: LinearProgressIndicator(
              value: widget.progress,
              backgroundColor: Colors.transparent,
              color: const Color(0xFF38BDF8).withOpacity(0.4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children:[
                _buildCompactCounter(Icons.close_rounded, widget.incorrectCount, const Color(0xFFF43F5E), isAnimEnabled && !isIdle),
                centerTextWidget,
                _buildCompactCounter(Icons.check_rounded, widget.correctCount, const Color(0xFF10B981), isAnimEnabled && !isIdle),
              ],
            ),
          ),
        ],
      ),
    );

    if (isAnimEnabled && !isIdle) {
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: GlowPainter(
                animationValue: _controller.value,
                borderRadius: borderRadius,
                strokeWidth: 1.5,
                colors: const [Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFF38BDF8)]
            ),
            child: progressBody,
          );
        },
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3), width: 1.5),
      ),
      child: progressBody,
    );
  }

  Widget _buildCompactCounter(IconData icon, int count, Color color, bool animate) {
    Widget textWidget = Text(
      count.toString(),
      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
    );

    // Raqamlarga ozgina oq yaltirash qoshamiz
    if (animate && count > 0) {
      textWidget = textWidget.animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
        duration: const Duration(seconds: 2),
        color: Colors.white,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children:[
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 2),
        textWidget,
      ],
    );
  }
}