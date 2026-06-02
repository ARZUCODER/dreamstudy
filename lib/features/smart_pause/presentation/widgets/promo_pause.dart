import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';

class PromoPause extends StatelessWidget {
  const PromoPause({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.star_rounded, size: 50, color: Color(0xFFF59E0B)),
        ).animate().scale(duration: const Duration(milliseconds: 500)),
        const SizedBox(height: 20),
        Text("PRO O'quvchi Bo'ling!", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Text(
          "Cheksiz AI testlar yaratish, barcha video darslarni ochish va reklamalarsiz sayohat qilish uchun PRO darajaga o'ting.",
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () {
            // Kelajakda PRO sotib olish oynasiga o'tadi
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFF59E0B), width: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text("Batafsil ma'lumot", style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
        )
      ],
    );
  }
}