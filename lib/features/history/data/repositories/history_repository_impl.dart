import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/test_result_entity.dart';
import '../../domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  static const String _boxName = 'dreamstudy_history_v2';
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

  @override
  Future<void> saveTestResult(TestResultEntity result) async {
    try {
      final box = await _getBox();

      final item = {
        'testId': result.testId,
        'categoryId': result.categoryId,
        'userSelectedOptionIndex': result.userSelectedOptionIndex,
        'isCorrect': result.isCorrect,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await box.add(json.encode(item));

      if (box.length > 2000) {
        await box.deleteAt(0);
      }
    } catch (e) {}
  }

  @override
  Future<List<TestResultEntity>> getMistakes() async {
    try {
      final box = await _getBox();
      final mistakes = <TestResultEntity>[];

      for (int i = 0; i < box.length; i++) {
        final data = box.getAt(i) as String?;
        if (data != null) {
          final map = json.decode(data);
          if (map['isCorrect'] == false) {
            mistakes.add(TestResultEntity(
              testId: map['testId'],
              categoryId: map['categoryId'],
              userSelectedOptionIndex: map['userSelectedOptionIndex'],
              isCorrect: map['isCorrect'],
            ));
          }
        }
      }
      return mistakes.reversed.toList();
    } catch (e) {
      return[];
    }
  }

  @override
  Future<void> clearHistory() async {
    try {
      final box = await _getBox();
      await box.clear();
    } catch (e) {}
  }
}