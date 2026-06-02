import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/course_models.dart';

class CoursesLocalDataSource {
  Future<List<CourseSubject>> getSubjectsIndex() async {
    try {
      final String response = await rootBundle.loadString('assets/data/courses_index.json');
      final List<dynamic> data = json.decode(response);
      return data.map((e) => CourseSubject.fromJson(e)).toList();
    } catch (e) {
      return[
        CourseSubject(
          id: "error_fallback",
          title: "Xatolik yuz berdi",
          description: "courses_index.json fayli topilmadi.",
          icon: "Calculator",
          color: "0xFFF43F5E",
          lessons: [],
        )
      ];
    }
  }

  Future<CourseSubject?> getSubjectWithLessons(String subjectId) async {
    try {
      final subjects = await getSubjectsIndex();
      final baseSubject = subjects.firstWhere((s) => s.id == subjectId);

      final String response = await rootBundle.loadString('assets/data/courses/$subjectId.json');
      final Map<String, dynamic> data = json.decode(response);

      final List<CourseLesson> loadedLessons = (data['lessons'] as List)
          .map((e) => CourseLesson.fromJson(e))
          .toList();

      return CourseSubject(
        id: baseSubject.id,
        title: baseSubject.title,
        description: baseSubject.description,
        icon: baseSubject.icon,
        color: baseSubject.color,
        lessons: loadedLessons,
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> getUiConfig() async {
    try {
      final String response = await rootBundle.loadString('assets/config/ui_config.json');
      final data = json.decode(response);
      return data['show_bottom_navigation'] ?? true;
    } catch (e) {
      return true;
    }
  }
}