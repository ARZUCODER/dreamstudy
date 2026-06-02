import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_tests_repository.dart';

final adminTestsProvider = StateNotifierProvider<AdminTestsNotifier, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return AdminTestsNotifier(ref.read(adminTestsRepositoryProvider));
});

class AdminTestsNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminTestsRepository _repository;

  AdminTestsNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchTests();
  }

  Future<void> fetchTests() async {
    state = const AsyncValue.loading();
    try {
      final tests = await _repository.getAllTests();
      state = AsyncValue.data(tests);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> toggleVisibility(String testId, bool currentVisibility) async {
    try {
      await _repository.toggleTestVisibility(testId, currentVisibility);
      await fetchTests();
    } catch (e) {}
  }

  Future<void> deleteTest(String testId) async {
    try {
      await _repository.deleteTest(testId);
      await fetchTests();
    } catch (e) {}
  }
}