import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';

class VideoSuggestionPause extends StatelessWidget {
  const VideoSuggestionPause({super.key});

  @override
  Widget build(BuildContext context) {
    // Kelajakda bu yerga AI tavsiyasi bilan video nomi va ID si keladi
    const suggestedVideoTitle = "Amir Temur va uning imperiyasi";

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF38BDF8).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.ondemand_video_rounded, size: 50, color: Color(0xFF38BDF8)),
        ).animate().scale(duration: const Duration(milliseconds: 500)),
        const SizedBox(height: 20),
        Text("Siz uchun Video Dars", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Text(
          "Shu mavzuni yanada chuqurroq o'rganish uchun quyidagi video darsni tavsiya qilamiz:",
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            context.push('/videos');
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF38BDF8), width: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF38BDF8)),
          label: Text(suggestedVideoTitle, style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
        )
      ],
    );
  }
}