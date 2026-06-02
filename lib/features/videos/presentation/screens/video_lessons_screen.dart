import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/presentation/widgets/custom_drawer.dart';
import '../../domain/entities/video_category_entity.dart';
import '../providers/video_provider.dart';
import '../widgets/video_list_item.dart';

class VideoLessonsScreen extends ConsumerWidget {
  const VideoLessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoCategoriesAsync = ref.watch(videoCategoriesProvider);

    return videoCategoriesAsync.when(
      data: (categories) {
        return DefaultTabController(
          length: categories.length,
          child: Scaffold(
            backgroundColor: const Color(0xFF0F172A),
            drawer: const CustomDrawer(),
            appBar: AppBar(
              backgroundColor: const Color(0xFF1E293B),
              iconTheme: const IconThemeData(color: Colors.white),
              title: const Text("Darslar", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              bottom: TabBar(
                isScrollable: true,
                indicatorColor: const Color(0xFF38BDF8),
                indicatorWeight: 3,
                labelColor: const Color(0xFF38BDF8),
                unselectedLabelColor: const Color(0xFF94A3B8),
                tabs: categories
                    .map((category) => Tab(text: category.title))
                    .toList(),
              ),
            ),
            body: TabBarView(
              children: categories.map((category) {
                return _buildVideoList(context, category);
              }).toList(),
            ),
          ),
        );
      },
      loading: () => Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text("Darslar", style: TextStyle(color: Colors.white)),
        ),
        body: const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
      ),
      error: (err, stack) => Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text("Xatolik", style: TextStyle(color: Colors.white)),
        ),
        body: Center(child: Text(err.toString(), style: const TextStyle(color: Color(0xFFF43F5E)))),
      ),
    );
  }

  Widget _buildVideoList(BuildContext context, VideoCategoryEntity category) {
    if (category.videos.isEmpty) {
      return Center(
        child: Text(
          "${category.title} uchun darslar topilmadi",
          style: const TextStyle(color: Color(0xFF94A3B8)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      physics: const BouncingScrollPhysics(),
      itemCount: category.videos.length,
      itemBuilder: (context, index) {
        final video = category.videos[index];
        return VideoListItem(video: video);
      },
    );
  }
}