import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class CreateGroupScreen extends StatelessWidget {
  const CreateGroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text("Duel Guruh Yaratish", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children:[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF38BDF8).withOpacity(0.1),
                    boxShadow:[
                      BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.3), blurRadius: 40, spreadRadius: 10)
                    ]
                ),
                child: const Icon(Icons.rocket_launch_rounded, size: 80, color: Color(0xFF38BDF8)),
              ).animate().scale(duration: const Duration(milliseconds: 600), curve: Curves.easeOutBack),

              const SizedBox(height: 32),

              Text(
                "Duel yaratish uchun test tanlang",
                textAlign: TextAlign.center,
                style: AppTextStyles.h1.copyWith(color: Colors.white),
              ).animate().fadeIn(delay: const Duration(milliseconds: 200)),

              const SizedBox(height: 12),

              Text(
                "Do'stlaringiz bilan jonli o'ynash uchun avval o'zingizga yoqqan test to'plamini tanlashingiz kerak. Quyidagi bo'limlardan biriga o'tib, test ichidagi 'Do'stlar bilan Duel o'ynash' tugmasini bosing.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
              ).animate().fadeIn(delay: const Duration(milliseconds: 300)),

              const SizedBox(height: 48),

              _buildNavigateButton(
                context: context,
                title: "Mening Testlarim",
                subtitle: "AI orqali yaratgan shaxsiy testlaringiz",
                icon: Icons.folder_special_rounded,
                color: const Color(0xFF38BDF8),
                route: '/my-tests',
                delayMs: 400,
              ),

              const SizedBox(height: 16),

              _buildNavigateButton(
                context: context,
                title: "Mavzuli Testlar",
                subtitle: "Tayyor galaktik test to'plamlari",
                icon: Icons.map_rounded,
                color: const Color(0xFFF59E0B),
                route: '/roadmap',
                delayMs: 500,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigateButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
    required int delayMs,
  }) {
    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.5), width: 2),
          boxShadow:[
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))
          ],
        ),
        child: Row(
          children:[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:[
                  Text(title, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs)).slideY(begin: 0.2);
  }
}