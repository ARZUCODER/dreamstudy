import '../entities/test_set_entity.dart';
import '../repositories/feed_repository.dart';

class GetFeedUseCase {
  final FeedRepository repository;

  GetFeedUseCase(this.repository);

  // Qaytuvchi tur: List<TestSetEntity>
  Future<List<TestSetEntity>> call() {
    return repository.getFeedSets();
  }
}