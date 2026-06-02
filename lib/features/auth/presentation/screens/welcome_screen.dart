import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_text_styles.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children:[
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF38BDF8).withOpacity(0.2),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                duration: const Duration(seconds: 4),
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.2, 1.2)),
          ),
          Positioned(
            bottom: -150,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF818CF8).withOpacity(0.2),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                duration: const Duration(seconds: 5),
                begin: const Offset(1.2, 1.2),
                end: const Offset(0.8, 0.8)),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 60.0, sigmaY: 60.0),
            child: Container(
              color: Colors.transparent,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children:[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF38BDF8).withOpacity(0.1),
                        boxShadow:[
                          BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.3), blurRadius: 40, spreadRadius: 10)
                        ]
                    ),
                    child: const Icon(
                      Icons.rocket_launch_rounded,
                      size: 80,
                      color: Color(0xFF38BDF8),
                    ),
                  ).animate().fade(duration: const Duration(milliseconds: 500)).scale(delay: const Duration(milliseconds: 200), curve: Curves.elasticOut),
                  const SizedBox(height: 32),
                  Text(
                    "Dreamstudyga Xush Kelibsiz!",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 300)).slideY(begin: 0.2),
                  const SizedBox(height: 12),
                  Text(
                    "Galaktik ta'lim tizimiga ulanish uchun tizimga kiring yoki ro'yxatdan o'ting.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)).slideY(begin: 0.2),
                  const SizedBox(height: 48),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.5), width: 1.5),
                        boxShadow:[
                          BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.1), blurRadius: 20, spreadRadius: 2)
                        ]
                    ),
                    child: Row(
                      children:[
                        const Text("🎁", style: TextStyle(fontSize: 36)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            "Hozir ro'yxatdan o'ting va sun'iy intellektdan 1 OY davomida BEPUL foydalaning!",
                            style: AppTextStyles.bodySmall.copyWith(
                              color: const Color(0xFFFCD34D),
                              fontWeight: FontWeight.bold,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 500)).scale(curve: Curves.easeOutBack),
                  const Spacer(),
                  Container(
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors:[Color(0xFF38BDF8), Color(0xFF818CF8)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow:[
                        BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () => context.push('/login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text("TIZIMGA KIRISH", style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    ),
                  ).animate().slideY(begin: 1, end: 0, delay: const Duration(milliseconds: 600), curve: Curves.easeOut),
                  const SizedBox(height: 16),
                  Container(
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF38BDF8), width: 2),
                      color: const Color(0xFF1E293B).withOpacity(0.5),
                    ),
                    child: OutlinedButton(
                      onPressed: () => context.push('/register'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text("RO'YXATDAN O'TISH", style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    ),
                  ).animate().slideY(begin: 1, end: 0, delay: const Duration(milliseconds: 700), curve: Curves.easeOut),
                  const SizedBox(height: 32),
                  TextButton(
                    onPressed: () => context.go('/courses'),
                    child: Text(
                      "Keyinroq kirish (Asosiy oynaga qaytish)",
                      style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), decoration: TextDecoration.underline),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 800)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}