import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.uid,
    required super.email,
    super.displayName,
    super.photoUrl,
    required super.selectedSubjects,
    required super.hasCompletedOnboarding,
    required super.createdAt,
    super.premiumExpiresAt,
    required super.currentStreak,
    super.lastActiveDate,
    required super.referralCode,
    super.referredBy,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoUrl: data['photoUrl'],
      selectedSubjects: Set<String>.from(data['selectedSubjects'] ?? []),
      hasCompletedOnboarding: data['hasCompletedOnboarding'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      premiumExpiresAt: data['premiumExpiresAt'] != null
          ? (data['premiumExpiresAt'] as Timestamp).toDate()
          : null,
      currentStreak: data['currentStreak'] ?? 1,
      lastActiveDate: data['lastActiveDate'] != null
          ? (data['lastActiveDate'] as Timestamp).toDate()
          : null,
      referralCode: data['referralCode'] ?? '',
      referredBy: data['referredBy'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'selectedSubjects': List<String>.from(selectedSubjects),
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'createdAt': createdAt,
      'premiumExpiresAt': premiumExpiresAt,
      'currentStreak': currentStreak,
      'lastActiveDate': lastActiveDate,
      'referralCode': referralCode,
      'referredBy': referredBy,
    };
  }
}