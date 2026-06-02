import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../feed/data/models/test_set_model.dart';
import '../../data/datasources/ai_test_generator_datasource.dart';

final aiTestGeneratorDataSourceProvider = Provider<AiTestGeneratorDataSource>((ref) {
  return AiTestGeneratorDataSource();
});

final aiTestGeneratorProvider = StateNotifierProvider<AiTestGeneratorNotifier, AsyncValue<TestSetModel?>>((ref) {
  return AiTestGeneratorNotifier(ref.read(aiTestGeneratorDataSourceProvider));
});

class AiTestGeneratorNotifier extends StateNotifier<AsyncValue<TestSetModel?>> {
  final AiTestGeneratorDataSource _dataSource;

  AiTestGeneratorNotifier(this._dataSource) : super(const AsyncValue.data(null));

  Future<void> generateTest({
    required String subject,
    required String topic,
    required String type,
    required int count,
    required String mode,
    Uint8List? imageBytes,
  }) async {
    state = const AsyncValue.loading();
    try {
      final jsonMap = await _dataSource.generateTest(
        subject: subject,
        topic: topic,
        type: type,
        count: count,
        mode: mode,
        imageBytes: imageBytes,
      );
      final testSet = TestSetModel.fromJson(jsonMap);
      state = AsyncValue.data(testSet);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}