import 'video_entity.dart';

class VideoCategoryEntity {
  final String key;
  final String title;
  final List<VideoEntity> videos;

  VideoCategoryEntity({
    required this.key,
    required this.title,
    required this.videos,
  });
}