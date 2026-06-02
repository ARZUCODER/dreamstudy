import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminTestsRepositoryProvider = Provider<AdminTestsRepository>((ref) {
  return AdminTestsRepository(FirebaseFirestore.instance);
});

class AdminTestsRepository {
  final FirebaseFirestore _firestore;

  AdminTestsRepository(this._firestore);

  Future<List<Map<String, dynamic>>> getAllTests() async {
    final snapshot = await _firestore.collection('tests').orderBy('created_at', descending: true).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> toggleTestVisibility(String testId, bool currentVisibility) async {
    await _firestore.collection('tests').doc(testId).update({
      'is_public': !currentVisibility,
    });
  }

  Future<void> deleteTest(String testId) async {
    await _firestore.collection('tests').doc(testId).delete();
  }
}