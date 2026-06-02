import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../../core/providers/dnd_provider.dart';
import '../../../../core/providers/idle_provider.dart';
import '../../../../core/theme/app_text_styles.dart';

class TutorialOverlay extends ConsumerStatefulWidget {
  final VoidCallback onClose;
  const TutorialOverlay({super.key, required this.onClose});

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay> {
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _startAnimationSequence();
  }

  void _startAnimationSequence() async {
    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _step = 1);

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _step = 2);

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _step = 3);

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final dndState = ref.watch(dndProvider);
    final shouldAnimate = isAnimEnabled && !isIdle;

    final isVerticalSwipe = dndState.swipeMode == SwipeMode.mode2;

    final List<String> hints =[
      "",
      isVerticalSwipe
          ? "Savollar orasida o'tish uchun pastga suring"
          : "Savollar orasida o'tish uchun chapga suring",
      "Javob variantini tanlash uchun ustiga bosing",
      isVerticalSwipe
          ? "Keyingi testga o'tish uchun chapga suring"
          : "Keyingi testga o'tish uchun pastga suring"
    ];

    return GestureDetector(
      onTap: widget.onClose,
      child: Material(
        color: const Color(0xFF0F172A).withOpacity(0.9),
        child: Stack(
          children:[
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Align(
                key: ValueKey<int>(_step),
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: size.height * 0.25, left: 24, right: 24),
                  child: Text(
                    hints[_step],
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 24),
                  ),
                ),
              ),
            ),

            if (_step == 1)
              _buildHandAnimation(
                key: const ValueKey("step1_pan"),
                icon: Icons.pan_tool_alt_rounded,
                isTap: false,
                begin: isVerticalSwipe
                    ? Offset(size.width * 0.5 - 30, size.height * 0.7)
                    : Offset(size.width * 0.7, size.height * 0.5),
                end: isVerticalSwipe
                    ? Offset(size.width * 0.5 - 30, size.height * 0.4)
                    : Offset(size.width * 0.3, size.height * 0.5),
                shouldAnimate: shouldAnimate,
              ),

            if (_step == 2)
              _buildHandAnimation(
                key: const ValueKey("step2_tap"),
                icon: Icons.touch_app_rounded,
                isTap: true,
                begin: Offset(size.width * 0.5 - 30, size.height * 0.6),
                shouldAnimate: shouldAnimate,
              ),

            if (_step == 3)
              _buildHandAnimation(
                key: const ValueKey("step3_pan_next"),
                icon: Icons.pan_tool_alt_rounded,
                isTap: false,
                begin: isVerticalSwipe
                    ? Offset(size.width * 0.7, size.height * 0.5)
                    : Offset(size.width * 0.5 - 30, size.height * 0.7),
                end: isVerticalSwipe
                    ? Offset(size.width * 0.3, size.height * 0.5)
                    : Offset(size.width * 0.5 - 30, size.height * 0.4),
                shouldAnimate: shouldAnimate,
              ),

            Positioned(
              bottom: 40,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
                    boxShadow:[
                      BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.3), blurRadius: 15, spreadRadius: 2)
                    ]
                ),
                child: TextButton(
                  onPressed: widget.onClose,
                  child: Text("O'tkazib yuborish", style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHandAnimation({
    required Key key,
    required IconData icon,
    required bool isTap,
    required Offset begin,
    Offset? end,
    required bool shouldAnimate,
  }) {
    Widget iconWidget = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFF59E0B), width: 2),
          boxShadow:[BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.5), blurRadius: 20)]
      ),
      child: Icon(icon, color: Colors.white, size: 60),
    );

    if (shouldAnimate) {
      if (isTap) {
        iconWidget = iconWidget
            .animate(key: key, onPlay: (c) => c.repeat(reverse: true))
            .scale(begin: const Offset(1, 1), end: const Offset(0.8, 0.8), duration: const Duration(milliseconds: 500));
      } else {
        iconWidget = iconWidget
            .animate(key: key, onPlay: (c) => c.repeat())
            .move(begin: begin, end: end, duration: const Duration(milliseconds: 1500), curve: Curves.easeInOut);
      }
    }

    if (isTap) {
      return Positioned(
        left: begin.dx,
        top: begin.dy,
        child: iconWidget,
      );
    }

    return iconWidget;
  }
}