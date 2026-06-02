class GroupMemberEntity {
  final String uid;
  final String name;
  final String? avatarUrl;
  final int score;
  final int progress; // Nechta savolga javob berdi
  final bool isFinished;

  GroupMemberEntity({
    required this.uid,
    required this.name,
    this.avatarUrl,
    this.score = 0,
    this.progress = 0,
    this.isFinished = false,
  });
}