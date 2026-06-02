import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/ai_fact_pause.dart';
import '../widgets/eye_exercise_pause.dart';
import '../widgets/mini_game_pause.dart';
import '../widgets/promo_pause.dart';
import '../widgets/video_suggestion_pause.dart';

enum PauseType {
  miniGame,
  aiFact,
  eyeExercise,
  promo,
  videoSuggestion,
}

final smartPauseProvider = Provider.autoDispose.family<PauseType, String>((ref, categoryId) {
  final random = Random();
  final List<PauseType> availablePauses = [];

  availablePauses.add(PauseType.aiFact);
  availablePauses.add(PauseType.eyeExercise);

  // Har 3-chi tanaffusda o'yin yoki promo chiqsin
  if (random.nextInt(3) == 0) {
    availablePauses.add(PauseType.miniGame);
    availablePauses.add(PauseType.promo);
  }

  // Har doim video tavsiyasi qo'shiladi, chunki u fan bo'yicha filtrlanadi
  availablePauses.add(PauseType.videoSuggestion);

  // Tasodifiy bittasini tanlaymiz
  return availablePauses[random.nextInt(availablePauses.length)];
});

final pauseWidgetProvider = Provider.autoDispose.family((ref, PauseType type) {
  switch (type) {
    case PauseType.miniGame:
      return const MiniGamePause();
    case PauseType.aiFact:
      return const AiFactPause();
    case PauseType.eyeExercise:
      return const EyeExercisePause();
    case PauseType.promo:
      return const PromoPause();
    case PauseType.videoSuggestion:
      return const VideoSuggestionPause();
  }
});