import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';

class MiniGamePause extends StatefulWidget {
  const MiniGamePause({super.key});

  @override
  State<MiniGamePause> createState() => _MiniGamePauseState();
}

class _MiniGamePauseState extends State<MiniGamePause> {
  int _tapCount = 0;
  bool _finished = false;

  void _onTap() {
    if (_finished) return;
    setState(() {
      _tapCount++;
      if (_tapCount >= 5) {
        _finished = true;
      }
    });
  }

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
          child: const Icon(Icons.sports_esports_rounded, size: 50, color: Color(0xFFF59E0B)),
        ),
        const SizedBox(height: 20),
        Text("Mini O'yin: Tezkor Bosish", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Text(
          "Fikringizni jamlash uchun sayyorani 5 marta tezlik bilan bosing!",
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: _onTap,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1E293B),
                boxShadow: [
                  BoxShadow(
                    color: _finished ? const Color(0xFF10B981).withOpacity(0.5) : const Color(0xFFF59E0B).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  )
                ]
            ),
            child: Center(
                child: _finished
                    ? const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 60).animate().scale()
                    : Text(
                  "$_tapCount/5",
                  style: AppTextStyles.h1.copyWith(color: const Color(0xFFF59E0B), fontSize: 28),
                )
            ),
          ),
        ),
      ],
    );
  }
}