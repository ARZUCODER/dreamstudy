import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/video_category_model.dart';
import '../models/video_model.dart';

abstract class VideoLocalDataSource {
  Future<List<VideoCategoryModel>> getCategoryIndex();
  Future<List<VideoModel>> getVideosForCategory(String categoryKey);
}

class VideoLocalDataSourceImpl implements VideoLocalDataSource {
  @override
  Future<List<VideoCategoryModel>> getCategoryIndex() async {
    final String response = await rootBundle.loadString('assets/videos/index.json');
    final data = json.decode(response) as Map<String, dynamic>;
    final categories = (data['categories'] as List)
        .map((catJson) => VideoCategoryModel.fromJson(catJson))
        .toList();
    return categories;
  }

  @override
  Future<List<VideoModel>> getVideosForCategory(String categoryKey) async {
    try {
      final path = 'assets/videos/$categoryKey.json';
      final String response = await rootBundle.loadString(path);
      final data = json.decode(response) as Map<String, dynamic>;
      final videos = (data['videos'] as List)
          .map((videoJson) => VideoModel.fromJson(videoJson))
          .toList();
      return videos;
    } catch (e) {
      return [];
    }
  }
}