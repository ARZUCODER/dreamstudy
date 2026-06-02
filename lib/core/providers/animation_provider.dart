import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dnd_provider.dart'; // LogoAnimationStyle ni olish uchun

final animationProvider = StateNotifierProvider<AnimationNotifier, bool>((ref) {
  return AnimationNotifier();
});

class AnimationNotifier extends StateNotifier<bool> {
  AnimationNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('animations_enabled') ?? true;
  }

  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    state = !state;
    await prefs.setBool('animations_enabled', state);
  }
}

// YANGI: Har 30 soniyada animatsiya uslubini almashtirib turuvchi taymer provider
final dynamicShimmerProvider = StateNotifierProvider<DynamicShimmerNotifier, LogoAnimationStyle>((ref) {
  return DynamicShimmerNotifier();
});

class DynamicShimmerNotifier extends StateNotifier<LogoAnimationStyle> {
  Timer? _timer;

  DynamicShimmerNotifier() : super(LogoAnimationStyle.aiThinking) {
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      state = state == LogoAnimationStyle.aiThinking
          ? LogoAnimationStyle.videoStyle
          : LogoAnimationStyle.aiThinking;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}