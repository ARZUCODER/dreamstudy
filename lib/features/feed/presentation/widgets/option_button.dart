import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../ai_mentor/presentation/widgets/mentor_markdown.dart';

class OptionButton extends ConsumerWidget {
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  const OptionButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAnimEnabled = ref.watch(animationProvider);

    Color backgroundColor = const Color(0xFF1E293B);
    Color borderColor = const Color(0xFF334155);
    Color textColor = Colors.white;
    List<BoxShadow>? shadows;

    List<Color>? shimmerColors;

    if (showResult) {
      if (isCorrect) {
        backgroundColor = const Color(0xFF10B981).withOpacity(0.15);
        borderColor = const Color(0xFF10B981);
        textColor = const Color(0xFF34D399);
        shadows =[BoxShadow(color: const Color(0xFF10B981).withOpacity(0.2), blurRadius: 15, spreadRadius: 1)];
        shimmerColors =[const Color(0xFF34D399), Colors.white, const Color(0xFF10B981), const Color(0xFF34D399)];
      } else if (isSelected && !isCorrect) {
        backgroundColor = const Color(0xFFF43F5E).withOpacity(0.15);
        borderColor = const Color(0xFFF43F5E);
        textColor = const Color(0xFFFB7185);
        shadows =[BoxShadow(color: const Color(0xFFF43F5E).withOpacity(0.2), blurRadius: 15, spreadRadius: 1)];
        shimmerColors =[const Color(0xFFFB7185), Colors.white, const Color(0xFFF43F5E), const Color(0xFFFB7185)];
      }
    } else if (isSelected) {
      backgroundColor = const Color(0xFF38BDF8).withOpacity(0.15);
      borderColor = const Color(0xFF38BDF8);
      textColor = const Color(0xFF7DD3FC);
      shadows =[BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.2), blurRadius: 15, spreadRadius: 1)];
    }

    Widget textWidget = MentorMarkdown(
      text: text,
      selectable: false,
      textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: textColor,
        fontSize: 16,
        fontWeight: isSelected || showResult ? FontWeight.bold : FontWeight.w500,
        height: 1.4,
      ),
    );

    if (showResult && isAnimEnabled && shimmerColors != null && (isCorrect || isSelected)) {
      textWidget = textWidget.animate(onPlay: (c) => c.repeat()).shimmer(
        duration: const Duration(seconds: 2),
        colors: shimmerColors,
      );
    }

    return GestureDetector(
      onTap: showResult ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: AppSizes.paddingMedium),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor, width: 2),
          borderRadius: BorderRadius.circular(20),
          boxShadow: shadows,
        ),
        child: Row(
          children:[
            Expanded(child: textWidget),

            if (showResult && isCorrect)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 28)
                  .animate()
                  .scale(duration: const Duration(milliseconds: 400), curve: Curves.easeOutBack),

            if (showResult && isSelected && !isCorrect)
              const Icon(Icons.cancel_rounded, color: Color(0xFFF43F5E), size: 28)
                  .animate()
                  .shake(duration: const Duration(milliseconds: 400)),
          ],
        ),
      ),
    );
  }
}