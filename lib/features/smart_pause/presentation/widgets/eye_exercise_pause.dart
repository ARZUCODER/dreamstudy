import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';

class EyeExercisePause extends StatefulWidget {
  const EyeExercisePause({super.key});

  @override
  State<EyeExercisePause> createState() => _EyeExercisePauseState();
}

class _EyeExercisePauseState extends State<EyeExercisePause> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _animation = TweenSequence<Offset>([
      TweenSequenceItem(tween: Tween(begin: const Offset(-80, 0), end: const Offset(80, 0)), weight: 1),
      TweenSequenceItem(tween: Tween(begin: const Offset(80, 0), end: const Offset(80, -50)), weight: 1),
      TweenSequenceItem(tween: Tween(begin: const Offset(80, -50), end: const Offset(-80, -50)), weight: 1),
      TweenSequenceItem(tween: Tween(begin: const Offset(-80, -50), end: const Offset(-80, 0)), weight: 1),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.remove_red_eye_rounded, size: 50, color: Color(0xFF10B981)),
        ),
        const SizedBox(height: 20),
        Text("Ko'z Mashqi", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Text(
          "Ko'zingizni nuqtadan uzmasdan uning harakatini takrorlang.",
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 24),
        Container(
          height: 80,
          width: 200,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155), width: 2),
          ),
          child: Center(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: _animation.value,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFF38BDF8),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}