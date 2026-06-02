import '../entities/test_set_entity.dart';

abstract class FeedRepository {
  // Foydalanuvchi tanlagan fanlarni parametr sifatida qabul qiladi
  Future<List<TestSetEntity>> getFeedSets({Set<String>? selectedSubjects});
}