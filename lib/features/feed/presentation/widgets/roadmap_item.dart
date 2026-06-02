import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/test_set_entity.dart';
import 'roadmap_path_painter.dart';

class RoadmapItem extends StatelessWidget {
  final TestSetEntity testSet;
  final int index;
  final bool isLast;
  final VoidCallback onTap;

  const RoadmapItem({
    super.key,
    required this.testSet,
    required this.index,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double amplitude = MediaQuery.of(context).size.width * 0.25;
    final double currentDx = sin(index * 0.8) * amplitude;
    final double nextDx = sin((index + 1) * 0.8) * amplitude;

    final isMajburiy = testSet.testType == 'Majburiy';
    final nodeColor = isMajburiy ? AppColors.warning : AppColors.primary;
    final nodeIcon = isMajburiy ? Icons.star_rounded : Icons.school_rounded;

    return SizedBox(
      height: 160,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children:[
          CustomPaint(
            size: const Size(double.infinity, 160),
            painter: RoadmapPathPainter(
              currentDx: currentDx,
              nextDx: nextDx,
              isLast: isLast,
            ),
          ),
          Transform.translate(
            offset: Offset(currentDx, 0),
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children:[
                  Container(
                    width: 160,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: nodeColor.withOpacity(0.4), width: 2),
                      boxShadow:[
                        BoxShadow(
                          color: nodeColor.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Text(
                      testSet.topicId,
                      style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold, color: nodeColor),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.5),
                  Container(
                    width: 75,
                    height: 75,
                    decoration: BoxDecoration(
                      color: nodeColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow:[
                        BoxShadow(
                          color: nodeColor.withOpacity(0.5),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Center(
                      child: Icon(nodeIcon, color: Colors.white, size: 36),
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 2.seconds)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}