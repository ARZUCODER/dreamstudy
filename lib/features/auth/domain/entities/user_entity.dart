class UserEntity {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final Set<String> selectedSubjects;
  final bool hasCompletedOnboarding;
  final DateTime createdAt;
  final DateTime? premiumExpiresAt;
  final int currentStreak;
  final DateTime? lastActiveDate;
  final String referralCode;
  final String? referredBy;

  UserEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.selectedSubjects,
    required this.hasCompletedOnboarding,
    required this.createdAt,
    this.premiumExpiresAt,
    required this.currentStreak,
    this.lastActiveDate,
    required this.referralCode,
    this.referredBy,
  });
}