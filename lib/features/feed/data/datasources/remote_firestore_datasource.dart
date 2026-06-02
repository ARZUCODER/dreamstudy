import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/test_model.dart';
import '../models/test_set_model.dart';

abstract class RemoteFirestoreDataSource {
  Future<List<TestSetModel>> getLatestUgcTests();
  Future<List<String>> getAllPublicCategoryIds();
  Future<void> uploadTest(TestModel test);
}

class RemoteFirestoreDataSourceImpl implements RemoteFirestoreDataSource {
  final FirebaseFirestore _firestore;

  RemoteFirestoreDataSourceImpl(this._firestore);

  @override
  Future<List<TestSetModel>> getLatestUgcTests() async {
    try {
      final querySnapshot = await _firestore
          .collection('tests')
          .where('is_public', isEqualTo: true)
          .orderBy('created_at', descending: true)
          .limit(15)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return TestSetModel.fromJson(data);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<String>> getAllPublicCategoryIds() async {
    try {
      final querySnapshot = await _firestore
          .collection('tests')
          .where('is_public', isEqualTo: true)
          .limit(50) // Oxirgi 50 ta testdagi fanlarni olamiz
          .get();

      final categories = querySnapshot.docs.map((doc) => doc.data()['category_id'] as String).toSet();
      return categories.toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> uploadTest(TestModel test) async {
    final data = test.toJson();
    data['created_at'] = FieldValue.serverTimestamp();
    data['is_public'] = true;

    await _firestore.collection('tests').add(data);
  }
}