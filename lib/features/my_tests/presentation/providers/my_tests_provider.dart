import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../feed/data/models/test_set_model.dart';
import '../../data/datasources/my_tests_local_datasource.dart';
import '../../data/datasources/share_remote_datasource.dart';

final myTestsLocalDataSourceProvider = Provider((ref) => MyTestsLocalDataSource());
final shareRemoteDataSourceProvider = Provider((ref) => ShareRemoteDataSource());

final myTestsProvider = StateNotifierProvider<MyTestsNotifier, AsyncValue<List<TestSetModel>>>((ref) {
  return MyTestsNotifier(ref.read(myTestsLocalDataSourceProvider));
});

class MyTestsNotifier extends StateNotifier<AsyncValue<List<TestSetModel>>> {
  final MyTestsLocalDataSource _localDataSource;

  MyTestsNotifier(this._localDataSource) : super(const AsyncValue.loading()) {
    loadTests();
  }

  Future<void> loadTests() async {
    try {
      final tests = await _localDataSource.getSavedTests();
      state = AsyncValue.data(tests);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> saveTest(TestSetModel test) async {
    await _localDataSource.saveTest(test);
    await loadTests();
  }

  Future<void> deleteTest(String id) async {
    await _localDataSource.deleteTest(id);
    await loadTests();
  }
}