import 'test_entity.dart';

class TestSetEntity {
  final String id;
  final String categoryId;
  final String topicId;
  final String testType;
  final String title;
  final String description;
  final String author;
  final List<TestEntity> questions;

  const TestSetEntity({
    required this.id,
    required this.categoryId,
    required this.topicId,
    required this.testType,
    required this.title,
    required this.description,
    required this.author,
    required this.questions,
  });
}