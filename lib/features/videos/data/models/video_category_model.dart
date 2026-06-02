import '../../domain/entities/video_category_entity.dart';

class VideoCategoryModel extends VideoCategoryEntity {
  VideoCategoryModel({
    required super.key,
    required super.title,
    required super.videos,
  });

  factory VideoCategoryModel.fromJson(Map<String, dynamic> json) {
    return VideoCategoryModel(
      key: json['key'] as String,
      title: json['title'] as String,
      videos: [],
    );
  }
}