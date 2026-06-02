import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/test_set_model.dart';

abstract class LocalTestDataSource {
  Future<TestSetModel?> getTestSetByCategory(String category, String fileIndex, {bool isMajburiy = false});
  Future<Map<String, dynamic>> getIndexManifest();
}

class LocalTestDataSourceImpl implements LocalTestDataSource {
  @override
  Future<Map<String, dynamic>> getIndexManifest() async {
    final String response = await rootBundle.loadString('assets/index.json');
    return json.decode(response);
  }

  @override
  Future<TestSetModel?> getTestSetByCategory(String category, String fileIndex, {bool isMajburiy = false}) async {
    try {
      final String blockFolder = isMajburiy ? 'majburiy' : 'asosiy';
      final String path = 'assets/$blockFolder/$category/$fileIndex';
      final String response = await rootBundle.loadString(path);
      final data = json.decode(response);

      data['test_type'] = isMajburiy ? 'Majburiy' : 'Asosiy';
      if (!data.containsKey('topic_id')) {
        data['topic_id'] = data['title'] ?? category;
      }

      return TestSetModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }
}