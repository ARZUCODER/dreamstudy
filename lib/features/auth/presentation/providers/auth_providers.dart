import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/guest_service.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../../../profile/domain/repositories/user_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/services/brute_force_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

final bruteForceServiceProvider = Provider<BruteForceService>((ref) {
  return BruteForceService();
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(bruteForceServiceProvider),
    ref.watch(userRepositoryProvider),
  );
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _authRepository;
  final BruteForceService _bruteForceService;
  final UserRepository _userRepository;

  AuthNotifier(this._authRepository, this._bruteForceService, this._userRepository)
      : super(const AsyncValue.data(null));

  String _generateReferralCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }

  Future<void> _processReferralBonus(String referralCode) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('referralCode', isEqualTo: referralCode)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final referrerDoc = query.docs.first;
        final currentPremium = referrerDoc.data()['premiumExpiresAt'] != null
            ? (referrerDoc.data()['premiumExpiresAt'] as Timestamp).toDate()
            : DateTime.now();

        final newPremiumDate = currentPremium.isBefore(DateTime.now())
            ? DateTime.now().add(const Duration(days: 7))
            : currentPremium.add(const Duration(days: 7));

        await referrerDoc.reference.update({
          'premiumExpiresAt': newPremiumDate,
        });
      }
    } catch (e) {}
  }

  Future<void> _createNewUserInFirestore(User user, {String? referredByCode}) async {
    final userExists = await _userRepository.getUser(user.uid);

    if (userExists == null) {
      final prefs = await SharedPreferences.getInstance();
      final localSubjects = prefs.getStringList('local_selected_subjects');

      Set<String> initialSubjects = {"Matematika", "Ona tili", "Tarix"};
      if (localSubjects != null && localSubjects.isNotEmpty) {
        initialSubjects = localSubjects.toSet();
      }

      int premiumDays = 30;
      if (referredByCode != null && referredByCode.isNotEmpty) {
        premiumDays += 7;
        await _processReferralBonus(referredByCode);
      }

      final newUser = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        selectedSubjects: initialSubjects,
        hasCompletedOnboarding: true,
        createdAt: DateTime.now(),
        premiumExpiresAt: DateTime.now().add(Duration(days: premiumDays)),
        currentStreak: 1,
        lastActiveDate: DateTime.now(),
        referralCode: _generateReferralCode(),
        referredBy: referredByCode,
      );

      await _userRepository.createUser(newUser);
    }
  }

  Future<void> updateStreakOnLogin(String uid) async {
    final user = await _userRepository.getUser(uid);
    if (user != null) {
      final now = DateTime.now();
      final lastActive = user.lastActiveDate ?? now;
      final difference = DateTime(now.year, now.month, now.day).difference(DateTime(lastActive.year, lastActive.month, lastActive.day)).inDays;

      int newStreak = user.currentStreak;

      if (difference == 1) {
        newStreak += 1;
      } else if (difference > 1) {
        newStreak = 1;
      }

      if (difference > 0) {
        await _userRepository.updateUser(uid, {
          'currentStreak': newStreak,
          'lastActiveDate': now,
        });
      }
    }
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final isLocked = await _bruteForceService.isLockedOut(email);
      if (isLocked) {
        throw Exception("Urinishlar soni oshib ketdi. Akkaunt 24 soatga vaqtincha bloklandi.");
      }

      final credential = await _authRepository.signInWithEmailAndPassword(email, password);
      await _bruteForceService.recordSuccessfulAttempt(email);

      if (credential.user != null) {
        await updateStreakOnLogin(credential.user!.uid);
        await GuestService.clearGuestOnLogin();
      }

      state = const AsyncValue.data(null);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        await _bruteForceService.recordFailedAttempt(email);
      }
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  Future<bool> createUserWithEmailAndPassword(String email, String password, {String? referralCode}) async {
    state = const AsyncValue.loading();
    try {
      final userCredential = await _authRepository.createUserWithEmailAndPassword(email, password);
      if (userCredential.user != null) {
        await _createNewUserInFirestore(userCredential.user!, referredByCode: referralCode);
        await GuestService.clearGuestOnLogin();
      }
      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  Future<bool> signInWithGoogle({String? referralCode}) async {
    state = const AsyncValue.loading();
    try {
      final userCredential = await _authRepository.signInWithGoogle();
      if (userCredential.user != null) {
        final exists = await _userRepository.getUser(userCredential.user!.uid);
        if (exists == null) {
          await _createNewUserInFirestore(userCredential.user!, referredByCode: referralCode);
        } else {
          await updateStreakOnLogin(userCredential.user!.uid);
        }
        await GuestService.clearGuestOnLogin();
      }
      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _authRepository.signOut();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<bool> deleteAccount() async {
    state = const AsyncValue.loading();
    try {
      final user = _authRepository.getCurrentUser();
      if (user != null) {
        await _userRepository.deleteUser(user.uid);
        await _authRepository.deleteAccount();
      }
      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }
}