import '../../domain/entities/test_set_entity.dart';
import 'test_model.dart';

class TestSetModel extends TestSetEntity {
  const TestSetModel({
    required super.id,
    required super.categoryId,
    required super.topicId,
    required super.testType,
    required super.title,
    required super.description,
    required super.author,
    required super.questions,
  });

  factory TestSetModel.fromJson(Map<String, dynamic> json) {
    return TestSetModel(
      id: json['id'] as String? ?? 'unknown',
      categoryId: json['category_id'] as String? ?? 'general',
      topicId: json['topic_id'] as String? ?? 'Mavzusiz',
      testType: json['test_type'] as String? ?? 'Asosiy',
      title: json['title'] as String? ?? 'Mavzusiz',
      description: json['description'] as String? ?? '',
      author: json['author'] as String? ?? 'Dreamstudy',
      questions: (json['tests'] as List?)
          ?.map((e) => TestModel.fromJson(e))
          .toList() ??[],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'topic_id': topicId,
      'test_type': testType,
      'title': title,
      'description': description,
      'author': author,
      'tests': questions.map((q) => (q as TestModel).toJson()).toList(),
    };
  }
}