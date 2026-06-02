import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/video_local_datasource.dart';
import '../../data/repositories/video_repository_impl.dart';
import '../../domain/entities/video_category_entity.dart';
import '../../domain/repositories/video_repository.dart';
import '../../domain/usecases/get_videos_usecase.dart';

final playingVideoIdProvider = StateProvider<String?>((ref) => null);

final videoLocalDataSourceProvider = Provider<VideoLocalDataSource>((ref) {
  return VideoLocalDataSourceImpl();
});

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepositoryImpl(ref.read(videoLocalDataSourceProvider));
});

final getVideosUseCaseProvider = Provider<GetVideosUseCase>((ref) {
  return GetVideosUseCase(ref.read(videoRepositoryProvider));
});

final videoCategoriesProvider =
FutureProvider<List<VideoCategoryEntity>>((ref) async {
  return ref.read(getVideosUseCaseProvider).call();
});