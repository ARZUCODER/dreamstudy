import '../../domain/entities/video_entity.dart';

class VideoModel extends VideoEntity {
  VideoModel({
    required super.id,
    required super.title,
    required super.author,
    required super.youtubeUrl,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      youtubeUrl: json['youtube_url'] as String,
    );
  }
}