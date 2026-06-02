class LeaderboardEntryEntity {
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final int score;
  final int totalQuestions;
  final Duration timeTaken; // Testni ishlashga ketgan umumiy vaqt
  final DateTime timestamp;

  LeaderboardEntryEntity({
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.score,
    required this.totalQuestions,
    required this.timeTaken,
    required this.timestamp,
  });
}