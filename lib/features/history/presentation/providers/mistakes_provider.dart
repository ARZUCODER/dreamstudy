import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/test_result_entity.dart';
import '../../domain/repositories/history_repository.dart';
import '../../../../core/di/dependency_injection.dart'; // historyRepositoryProvider uchun

final mistakesProvider = StateNotifierProvider<MistakesNotifier, AsyncValue<List<TestResultEntity>>>((ref) {
  return MistakesNotifier(ref.read(historyRepositoryProvider));
});

class MistakesNotifier extends StateNotifier<AsyncValue<List<TestResultEntity>>> {
  final HistoryRepository _repository;

  MistakesNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadMistakes();
  }

  Future<void> loadMistakes() async {
    try {
      final mistakes = await _repository.getMistakes();
      state = AsyncValue.data(mistakes);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}