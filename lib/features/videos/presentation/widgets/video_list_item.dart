import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../domain/entities/video_entity.dart';

class VideoListItem extends StatelessWidget {
  final VideoEntity video;
  const VideoListItem({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    if (video.videoId == null) {
      return Card(
        color: const Color(0xFF1E293B),
        margin: const EdgeInsets.only(bottom: AppSizes.paddingLarge),
        child: const ListTile(
          title: Text("Noto'g'ri video havola", style: TextStyle(color: Color(0xFFF43F5E))),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        context.push('/play-video', extra: video);
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: AppSizes.paddingLarge),
        color: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: const Color(0xFF38BDF8).withOpacity(0.3), width: 1.5)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            _buildThumbnail(context),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.ondemand_video_rounded, color: Color(0xFF38BDF8)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:[
                        Text(
                          video.title,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          video.author,
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    final thumbnailUrl = 'https://img.youtube.com/vi/${video.videoId}/hqdefault.jpg';

    return Stack(
      alignment: Alignment.center,
      children:[
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.network(
            thumbnailUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFF0F172A),
              child: const Icon(Icons.play_circle_fill, size: 50, color: Color(0xFF334155)),
            ),
          ),
        ),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withOpacity(0.7),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF38BDF8), width: 2),
              boxShadow:[
                BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.3), blurRadius: 15, spreadRadius: 2)
              ]
          ),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
        ),
      ],
    );
  }
}