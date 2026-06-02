import '../../domain/entities/video_category_entity.dart';
import '../../domain/repositories/video_repository.dart';
import '../datasources/video_local_datasource.dart';

class VideoRepositoryImpl implements VideoRepository {
  final VideoLocalDataSource localDataSource;

  VideoRepositoryImpl(this.localDataSource);

  @override
  Future<List<VideoCategoryEntity>> getVideoCategories() async {
    final categoryModels = await localDataSource.getCategoryIndex();
    final List<VideoCategoryEntity> categoriesWithVideos = [];

    for (var categoryModel in categoryModels) {
      final videos = await localDataSource.getVideosForCategory(categoryModel.key);
      categoriesWithVideos.add(
        VideoCategoryEntity(
          key: categoryModel.key,
          title: categoryModel.title,
          videos: videos,
        ),
      );
    }
    return categoriesWithVideos;
  }
}