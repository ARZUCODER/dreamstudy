import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../ai_mentor/presentation/widgets/mentor_markdown.dart';

class ExplanationCard extends StatelessWidget {
  final String text;

  const ExplanationCard({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: AppSizes.paddingLarge),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5), width: 1.5),
          boxShadow:[
            BoxShadow(
              color: const Color(0xFF38BDF8).withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 2,
            )
          ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Row(
            children:[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBBF24).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lightbulb_rounded, color: Color(0xFFFBBF24), size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                  "AI Izohi",
                  style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFFFBBF24), fontWeight: FontWeight.bold)
              ),
            ],
          ),
          const SizedBox(height: 16),
          MentorMarkdown(
            text: text,
            selectable: false,
            textStyle: AppTextStyles.bodyMedium.copyWith(color: Colors.white, height: 1.6, fontSize: 15),
          ),
        ],
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 400)).slideY(begin: 0.2, end: 0);
  }
}