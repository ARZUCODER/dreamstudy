import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoEntity {
  final String id;
  final String title;
  final String author;
  final String youtubeUrl;

  VideoEntity({
    required this.id,
    required this.title,
    required this.author,
    required this.youtubeUrl,
  });

  String? get videoId {
    return YoutubePlayer.convertUrlToId(youtubeUrl);
  }
}