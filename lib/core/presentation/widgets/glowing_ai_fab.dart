import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/animation_provider.dart';
import '../../providers/idle_provider.dart';

class GlowingAiFab extends ConsumerStatefulWidget {
  final VoidCallback onPressed;

  const GlowingAiFab({super.key, required this.onPressed});

  @override
  ConsumerState<GlowingAiFab> createState() => _GlowingAiFabState();
}

class _GlowingAiFabState extends ConsumerState<GlowingAiFab> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _isExpanded = false;
        });
      }
    });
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

    if ((isIdle || !isAnimEnabled) && _controller.isAnimating) {
      _controller.stop();
    } else if (!isIdle && isAnimEnabled && !_controller.isAnimating) {
      _controller.repeat();
    }

    const double height = 56;
    const double borderRadius = 28;

    return GestureDetector(
      onTap: widget.onPressed,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            height: height,
            padding: EdgeInsets.symmetric(horizontal: _isExpanded ? 24 : 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B).withOpacity(0.7),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: const Color(0xFF818CF8).withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF818CF8).withOpacity(0.3),
                  blurRadius: 25,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children:[
                const Icon(Icons.auto_awesome_rounded, color: Color(0xFF818CF8), size: 24)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .shimmer(delay: 2.seconds, duration: 2.seconds, color: const Color(0xFF38BDF8))
                    .scale(begin: const Offset(1,1), end: const Offset(1.2, 1.2), duration: 1.seconds),
                AnimatedSize(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  child: _isExpanded
                      ? Row(
                    children:[
                      const SizedBox(width: 12),
                      Text(
                        "AI Yaratish",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      )
                    ],
                  )
                      : const SizedBox.shrink(),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}