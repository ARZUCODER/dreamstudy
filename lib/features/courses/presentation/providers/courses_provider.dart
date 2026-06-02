import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/courses_local_datasource.dart';
import '../../data/models/course_models.dart';

final coursesLocalDataSourceProvider = Provider<CoursesLocalDataSource>((ref) {
  return CoursesLocalDataSource();
});

// Asosiy sahifa uchun (Faqat fanlar muqovasi - tez ishlashi uchun)
final coursesProvider = FutureProvider<List<CourseSubject>>((ref) async {
  final dataSource = ref.watch(coursesLocalDataSourceProvider);
  return await dataSource.getSubjectsIndex();
});

// Fan ichiga kirganda o'z darslari bilan birga to'liq chaqirib oluvchi Provider
final subjectDetailProvider = FutureProvider.family<CourseSubject?, String>((ref, subjectId) async {
  final dataSource = ref.watch(coursesLocalDataSourceProvider);
  return await dataSource.getSubjectWithLessons(subjectId);
});

final bottomNavConfigProvider = FutureProvider<bool>((ref) async {
  final dataSource = ref.watch(coursesLocalDataSourceProvider);
  return await dataSource.getUiConfig();
});