import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class YouTubeShortsPlayer extends StatelessWidget {
  final String videoId;
  const YouTubeShortsPlayer({super.key, required this.videoId});

  @override
  Widget build(BuildContext context) {
    final String viewId = 'youtube-player-$videoId';

    // Web muhitida YouTube qisqa videosini IFrame orqali chizish
    ui_web.platformViewRegistry.registerViewFactory(viewId, (int viewId) {
      final iframe = html.IFrameElement()
        ..width = '100%'
        ..height = '100%'
        ..src = 'https://www.youtube.com/embed/$videoId?autoplay=1&mute=1&loop=1&playlist=$videoId&controls=0&rel=0&modestbranding=1&playsinline=1'
        ..style.border = 'none'
        ..allow = 'autoplay; fullscreen';
      return iframe;
    });

    return HtmlElementView(viewType: viewId);
  }
}