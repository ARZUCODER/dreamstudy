import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../feed/data/models/test_set_model.dart';

class MyTestsLocalDataSource {
  static const String _boxName = 'dreamstudy_my_tests_v2';
  bool _isInitialized = false;

  Future<Box> _getBox() async {
    if (!_isInitialized) {
      await Hive.initFlutter();
      _isInitialized = true;
    }
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  Future<void> saveTest(TestSetModel test) async {
    try {
      final box = await _getBox();
      await box.put(test.id, json.encode(test.toJson()));
    } catch (e) {}
  }

  Future<List<TestSetModel>> getSavedTests() async {
    try {
      final box = await _getBox();
      final tests = <TestSetModel>[];

      for (var key in box.keys) {
        final data = box.get(key) as String?;
        if (data != null) {
          tests.add(TestSetModel.fromJson(json.decode(data)));
        }
      }
      return tests;
    } catch (e) {
      return[];
    }
  }

  Future<void> deleteTest(String id) async {
    try {
      final box = await _getBox();
      await box.delete(id);
    } catch (e) {}
  }
}