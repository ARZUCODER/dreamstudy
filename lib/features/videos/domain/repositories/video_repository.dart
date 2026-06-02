import '../entities/video_category_entity.dart';

abstract class VideoRepository {
  Future<List<VideoCategoryEntity>> getVideoCategories();
}