import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/repositories/user_repository.dart';
import '../../../history/presentation/providers/mistakes_provider.dart'; // MANA SHU IMPORT QO'SHILDI

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(ref.watch(firestoreProvider));
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final currentUserProvider = StreamProvider<UserEntity?>((ref) {
  final uid = ref.watch(authStateChangesProvider).value?.uid;
  if (uid == null) {
    return Stream.value(null);
  }
  return ref.watch(userRepositoryProvider).getUserStream(uid);
});

final userStatsProvider = StateNotifierProvider<UserStatsNotifier, Map<String, int>>((ref) {
  final historyAsync = ref.watch(mistakesProvider);
  int mistakes = 0;
  if (historyAsync.hasValue) {
    mistakes = historyAsync.value!.length;
  }
  // Kelajakda bu yerdan to'liq statistika olinadi
  return UserStatsNotifier({'mistakes': mistakes});
});

class UserStatsNotifier extends StateNotifier<Map<String, int>> {
  UserStatsNotifier(super.initialState);

  void resetStats() {
    state = {'mistakes': 0};
  }
}

class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestore _firestore;
  static const String _usersCollection = 'users';

  UserRepositoryImpl(this._firestore);

  @override
  Future<void> createUser(UserModel user) async {
    await _firestore.collection(_usersCollection).doc(user.uid).set(user.toFirestore());
  }

  @override
  Future<UserEntity?> getUser(String uid) async {
    final doc = await _firestore.collection(_usersCollection).doc(uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    return null;
  }

  @override
  Stream<UserEntity?> getUserStream(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return UserModel.fromFirestore(snapshot);
      }
      return null;
    });
  }

  @override
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore.collection(_usersCollection).doc(uid).update(data);
  }

  @override
  Future<void> deleteUser(String uid) async {
    await _firestore.collection(_usersCollection).doc(uid).delete();
  }
}