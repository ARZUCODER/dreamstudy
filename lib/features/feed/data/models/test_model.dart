import '../../domain/entities/test_entity.dart';

class TestModel extends TestEntity {
  const TestModel({
    required super.id,
    required super.categoryId,
    required super.question,
    required super.options,
    required super.correctIndex,
    super.explanation,
    required super.timeLimitSec,
    super.isUgc,
  });

  factory TestModel.fromJson(Map<String, dynamic> json) {
    return TestModel(
      id: json['id'] as String,
      categoryId: json['category_id'] as String? ?? 'unknown',
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      correctIndex: json['correct_index'] as int,
      explanation: json['explanation'] as String?,
      timeLimitSec: json['time_limit_sec'] as int? ?? 0,
      isUgc: json['is_ugc'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'question': question,
      'options': options,
      'correct_index': correctIndex,
      'explanation': explanation,
      'time_limit_sec': timeLimitSec,
      'is_ugc': isUgc,
    };
  }
}