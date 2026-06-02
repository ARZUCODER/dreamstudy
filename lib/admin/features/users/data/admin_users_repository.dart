import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminUsersRepositoryProvider = Provider<AdminUsersRepository>((ref) {
  return AdminUsersRepository(FirebaseFirestore.instance);
});

class AdminUsersRepository {
  final FirebaseFirestore _firestore;

  AdminUsersRepository(this._firestore);

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['uid'] = doc.id;
      return data;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAllGuests() async {
    final snapshot = await _firestore.collection('guests').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['guestId'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> toggleUserBlock(String uid, bool isBlocked) async {
    await _firestore.collection('users').doc(uid).update({
      'isBlocked': isBlocked,
    });
  }

  Future<void> grantPremium(String uid, int days) async {
    final expiry = DateTime.now().add(Duration(days: days));
    await _firestore.collection('users').doc(uid).update({
      'premiumExpiresAt': expiry,
    });
  }

  Future<void> revokePremium(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'premiumExpiresAt': FieldValue.delete(),
    });
  }

  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  Future<void> deleteGuest(String guestId) async {
    await _firestore.collection('guests').doc(guestId).delete();
  }
}