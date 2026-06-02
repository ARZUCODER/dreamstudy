import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';

class AiFactPause extends StatelessWidget {
  const AiFactPause({super.key});

  @override
  Widget build(BuildContext context) {
    // Kelajakda bu yerga AI dan keladigan faktni qo'yasiz
    const fact = "Venera sayyorasida bir kun bir yildan uzoqroq davom etadi. U o'z o'qi atrofida juda sekin aylanadi.";

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF818CF8).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.psychology_rounded, size: 50, color: Color(0xFF818CF8)),
        ).animate().scale(duration: const Duration(milliseconds: 500)),
        const SizedBox(height: 20),
        Text("AI dan Qiziqarli Fakt", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Text(
          fact,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
        ),
      ],
    );
  }
}