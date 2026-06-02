import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminAuthNotifierProvider = StateNotifierProvider<AdminAuthNotifier, AsyncValue<bool>>((ref) {
  return AdminAuthNotifier();
});

class AdminAuthNotifier extends StateNotifier<AsyncValue<bool>> {
  AdminAuthNotifier() : super(const AsyncValue.data(false));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final doc = await FirebaseFirestore.instance.collection('admins').doc(cred.user!.uid).get();

      if (doc.exists) {
        state = const AsyncValue.data(true);
      } else {
        await FirebaseAuth.instance.signOut();
        state = AsyncValue.error("ACCESS DENIED: NOT AN ADMIN", StackTrace.current);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    state = const AsyncValue.data(false);
  }
}