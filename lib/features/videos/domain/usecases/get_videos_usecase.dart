import '../entities/video_category_entity.dart';
import '../repositories/video_repository.dart';

class GetVideosUseCase {
  final VideoRepository repository;

  GetVideosUseCase(this.repository);

  Future<List<VideoCategoryEntity>> call() {
    return repository.getVideoCategories();
  }
}