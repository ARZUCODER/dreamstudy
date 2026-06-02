import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CourseProgressState {
  final List<String> completedLessons;
  final List<String> completedSteps;
  final Map<String, int> quizScores;

  CourseProgressState({
    required this.completedLessons,
    required this.completedSteps,
    required this.quizScores,
  });

  CourseProgressState copyWith({
    List<String>? completedLessons,
    List<String>? completedSteps,
    Map<String, int>? quizScores,
  }) {
    return CourseProgressState(
      completedLessons: completedLessons ?? this.completedLessons,
      completedSteps: completedSteps ?? this.completedSteps,
      quizScores: quizScores ?? this.quizScores,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completedLessons': completedLessons,
      'completedSteps': completedSteps,
      'quizScores': quizScores,
    };
  }

  factory CourseProgressState.fromJson(Map<String, dynamic> json) {
    return CourseProgressState(
      completedLessons: List<String>.from(json['completedLessons'] ?? []),
      completedSteps: List<String>.from(json['completedSteps'] ??[]),
      quizScores: Map<String, int>.from(json['quizScores'] ?? {}),
    );
  }
}

final courseProgressProvider = StateNotifierProvider<CourseProgressNotifier, CourseProgressState>((ref) {
  return CourseProgressNotifier();
});

class CourseProgressNotifier extends StateNotifier<CourseProgressState> {
  static const _key = 'dreamstudy_course_progress_v2';

  CourseProgressNotifier() : super(CourseProgressState(completedLessons: [], completedSteps:[], quizScores: {})) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data != null) {
      try {
        final decoded = json.decode(data);
        state = CourseProgressState.fromJson(decoded);
      } catch (e) {
        state = CourseProgressState(completedLessons: [], completedSteps:[], quizScores: {});
      }
    }
  }

  Future<void> _save(CourseProgressState newState) async {
    state = newState;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(newState.toJson()));
  }

  void markStepCompleted(String lessonId, String step) {
    final stepKey = '${lessonId}_$step';
    if (state.completedSteps.contains(stepKey)) return;

    final newSteps = List<String>.from(state.completedSteps)..add(stepKey);
    _save(state.copyWith(completedSteps: newSteps));
  }

  void markLessonCompleted(String lessonId) {
    if (state.completedLessons.contains(lessonId)) return;
    final newCompleted = List<String>.from(state.completedLessons)..add(lessonId);
    _save(state.copyWith(completedLessons: newCompleted));
  }

  void saveQuizScore(String lessonId, int score) {
    final newScores = Map<String, int>.from(state.quizScores);
    newScores[lessonId] = score;
    _save(state.copyWith(quizScores: newScores));
  }

  void resetProgress() {
    _save(CourseProgressState(completedLessons:[], completedSteps:[], quizScores: {}));
  }
}