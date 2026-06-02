class UserStatsEntity {
  final int totalSolved;
  final int totalCorrect;
  final int totalMistakes;
  final Map<String, double> categoryPerformance; // Masalan: {"matematika": 0.8, "tarix": 0.4}

  UserStatsEntity({
    required this.totalSolved,
    required this.totalCorrect,
    required this.totalMistakes,
    required this.categoryPerformance,
  });

  double get overallAccuracy => totalSolved == 0 ? 0.0 : totalCorrect / totalSolved;
}