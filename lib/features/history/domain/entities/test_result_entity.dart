class TestResultEntity {
  final String testId;
  final String categoryId;
  final int userSelectedOptionIndex;
  final bool isCorrect;

  TestResultEntity({
    required this.testId,
    required this.categoryId,
    required this.userSelectedOptionIndex,
    required this.isCorrect,
  });
}