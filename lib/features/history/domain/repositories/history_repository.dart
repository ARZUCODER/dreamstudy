import '../entities/test_result_entity.dart';

abstract class HistoryRepository {
  Future<void> saveTestResult(TestResultEntity result);
  Future<List<TestResultEntity>> getMistakes();
  Future<void> clearHistory();
}