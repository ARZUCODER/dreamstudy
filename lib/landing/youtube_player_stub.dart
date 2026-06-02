import 'package:flutter/material.dart';

class YouTubeShortsPlayer extends StatelessWidget {
  final String videoId;
  const YouTubeShortsPlayer({super.key, required this.videoId});

  @override
  Widget build(BuildContext context) {
    // Android va iOS'da IFrame o'rniga oddiy qora fon va Play rasmi chiqib turadi.
    // Asosiy ilova ichida esa shusiz ham youtube_player_flutter ishlatilgan.
    return Container(
      color: Colors.black,
      child: const Center(
        child: Icon(Icons.play_circle_fill, color: Colors.white, size: 50),
      ),
    );
  }
}