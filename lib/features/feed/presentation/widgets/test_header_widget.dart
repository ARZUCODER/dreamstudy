import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../../core/providers/idle_provider.dart';
import 'glowing_chip.dart';
import 'glowing_circular_progress.dart';

class TestHeaderWidget extends ConsumerWidget {
  final String categoryId;
  final AnimationController timerController;
  final int currentIndex;
  final int totalQuestions;
  final int correctAnswers;
  final int incorrectAnswers;
  final bool showSubject;
  final bool showProgress;
  final bool showRanking;
  final String testSetId;
  final String? groupId;

  const TestHeaderWidget({
    super.key,
    required this.categoryId,
    required this.timerController,
    required this.currentIndex,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.showSubject,
    required this.showProgress,
    required this.showRanking,
    required this.testSetId,
    this.groupId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<String> planets = [
      'assets/planets/planet_1.png',
      'assets/planets/planet_2.png',
      'assets/planets/planet_3.png',
      'assets/planets/planet_4.png',
      'assets/planets/planet_5.png',
      'assets/planets/planet_6.png',
      'assets/planets/planet_7.png',
      'assets/planets/planet_8.png',
    ];

    final int hash = categoryId.hashCode.abs();
    final String planetAsset = planets[hash % planets.length];

    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final shouldAnimatePlanet = isAnimEnabled && !isIdle;

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Align(
              alignment: Alignment.centerLeft,
              child: showSubject
                  ? Row(
                children: [
                  Tooltip(
                    message: "Bu savol '$categoryId' ga tegishli. testga o'tish 🚀",
                    child: GestureDetector(
                      onTap: () => context.push('/roadmap'),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Image.asset(planetAsset, fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.public, color: Colors.blue)),
                      ).animate(target: shouldAnimatePlanet ? 1 : 0, onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: const Duration(seconds: 2)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: GlowingChip(text: categoryId),
                  ),
                ],
              )
                  : const SizedBox.shrink(),
            ),
          ),

          if (showProgress)
            Expanded(
              flex: 3,
              child: Center(
                child: AnimatedBuilder(
                  animation: timerController,
                  builder: (context, child) {
                    return GlowingCircularProgress(
                      progress: timerController.value,
                      centerText: "${currentIndex + 1}/$totalQuestions",
                      correctCount: correctAnswers,
                      incorrectCount: incorrectAnswers,
                    );
                  },
                ),
              ),
            ),

          const Expanded(
            flex: 2,
            child: SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}