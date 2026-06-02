import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../feed/data/models/test_set_model.dart';

class ShareRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> shareTestWithCode(TestSetModel test) async {
    final random = Random();
    final code = (100000 + random.nextInt(900000)).toString();

    final data = {
      'code': code,
      'test_data': test.toJson(),
      'created_at': FieldValue.serverTimestamp(),
      'expires_at': DateTime.now().add(const Duration(hours: 24)),
    };

    await _firestore.collection('shared_tests').doc(code).set(data);
    return code;
  }

  Future<TestSetModel?> getTestByCode(String code) async {
    final doc = await _firestore.collection('shared_tests').doc(code).get();
    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      final expiresAt = (data['expires_at'] as Timestamp).toDate();
      if (DateTime.now().isAfter(expiresAt)) {
        return null;
      }
      return TestSetModel.fromJson(data['test_data']);
    }
    return null;
  }

  Future<void> publishToFeed(TestSetModel test, String authorName) async {
    final data = test.toJson();
    data['author'] = "$authorName (AI)";
    data['is_public'] = true;
    data['is_ai_generated'] = true;
    data['created_at'] = FieldValue.serverTimestamp();

    await _firestore.collection('tests').add(data);
  }
}