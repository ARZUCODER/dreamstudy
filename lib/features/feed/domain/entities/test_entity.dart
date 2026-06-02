class TestEntity {
  final String id;
  final String categoryId;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final int timeLimitSec;
  final bool isUgc;

  const TestEntity({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
    required this.timeLimitSec,
    this.isUgc = false,
  });

  TestEntity copyWith({
    String? id,
    String? categoryId,
    String? question,
    List<String>? options,
    int? correctIndex,
    String? explanation,
    int? timeLimitSec,
    bool? isUgc,
  }) {
    return TestEntity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      question: question ?? this.question,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      explanation: explanation ?? this.explanation,
      timeLimitSec: timeLimitSec ?? this.timeLimitSec,
      isUgc: isUgc ?? this.isUgc,
    );
  }
}