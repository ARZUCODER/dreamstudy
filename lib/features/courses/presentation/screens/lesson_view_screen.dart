import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../videos/domain/entities/video_entity.dart';
import '../providers/courses_provider.dart';
import '../providers/course_progress_provider.dart';
import '../../data/models/course_models.dart';
import 'quiz_view_widget.dart';

enum LessonTab { video, theory, quiz }

class LessonViewScreen extends ConsumerStatefulWidget {
  final String subjectId;
  final String lessonId;

  const LessonViewScreen({super.key, required this.subjectId, required this.lessonId});

  @override
  ConsumerState<LessonViewScreen> createState() => _LessonViewScreenState();
}

class _LessonViewScreenState extends ConsumerState<LessonViewScreen> {
  LessonTab _activeTab = LessonTab.video;
  bool _quizStarted = false;

  YoutubePlayerController? _youtubeController;
  String? _currentVideoId;

  @override
  void dispose() {
    _youtubeController?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _markStepCompleted(String step) {
    ref.read(courseProgressProvider.notifier).markStepCompleted(widget.lessonId, step);
  }

  void _initYoutubePlayer(String videoId) {
    if (_currentVideoId != videoId) {
      _currentVideoId = videoId;
      _youtubeController?.dispose();
      _youtubeController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
          enableCaption: false,
          forceHD: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectAsync = ref.watch(subjectDetailProvider(widget.subjectId));
    final progress = ref.watch(courseProgressProvider);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_youtubeController != null && _youtubeController!.value.isFullScreen) {
          _youtubeController!.toggleFullScreenMode();
        } else {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          elevation: 0,
          centerTitle: true,
          title: Text("O'quv Mashg'uloti", style: AppTextStyles.h2.copyWith(color: Colors.white)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () {
              if (_youtubeController != null && _youtubeController!.value.isFullScreen) {
                _youtubeController!.toggleFullScreenMode();
              } else {
                context.pop();
              }
            },
          ),
        ),
        body: subjectAsync.when(
          data: (subject) {
            if (subject == null) {
              return const Center(child: Text("Dars topilmadi", style: TextStyle(color: Colors.white)));
            }

            final lesson = subject.lessons.firstWhere((l) => l.id == widget.lessonId, orElse: () => subject.lessons.first);

            final isLessonCompleted = progress.completedLessons.contains(lesson.id);
            final isVideoDone = progress.completedSteps.contains('${lesson.id}_video');
            final isTheoryDone = progress.completedSteps.contains('${lesson.id}_theory');
            final previousScore = progress.quizScores[lesson.id];
            final isQuizDone = previousScore != null && previousScore >= 60;

            final bool hasVideo = lesson.videoUrl != null && lesson.videoUrl!.trim().isNotEmpty;

            LessonTab currentTab = _activeTab;
            if (!hasVideo && currentTab == LessonTab.video) {
              currentTab = LessonTab.theory;
            }

            if (hasVideo && currentTab == LessonTab.video) {
              _initYoutubePlayer(lesson.videoUrl!);
            } else {
              _youtubeController?.pause();
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers:[
                SliverToBoxAdapter(
                  child: _buildHeader(subject, lesson, isLessonCompleted),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    height: 70.0,
                    child: Container(
                      color: const Color(0xFF1E293B),
                      alignment: Alignment.center,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children:[
                            if (hasVideo)
                              _buildTabButton(LessonTab.video, "Video dars", Icons.play_circle_fill_rounded, isVideoDone, currentTab),
                            _buildTabButton(LessonTab.theory, "Nazariy bilim", Icons.description_rounded, isTheoryDone, currentTab),
                            _buildTabButton(LessonTab.quiz, "Test sinovi", Icons.check_circle_rounded, isQuizDone, currentTab),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFF0F172A),
                    child: _buildTabContent(lesson, isLessonCompleted, previousScore, currentTab),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
          error: (e, s) => Center(child: Text("Xatolik yuz berdi: $e", style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }

  Widget _buildHeader(CourseSubject subject, CourseLesson lesson, bool isCompleted) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        border: Border(bottom: BorderSide(color: Color(0xFF334155), width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:[
              Text(subject.title.toUpperCase(), style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF10B981))),
                  child: Row(
                    children:[
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16),
                      const SizedBox(width: 4),
                      Text("Bajarilgan", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF10B981), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ).animate().scale(duration: const Duration(milliseconds: 400)),
            ],
          ),
          const SizedBox(height: 12),
          Text(lesson.title, style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 24)),
          const SizedBox(height: 8),
          Text(lesson.description, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  Widget _buildTabButton(LessonTab tab, String label, IconData icon, bool isDone, LessonTab currentTab) {
    final isActive = currentTab == tab;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeTab = tab;
          if (tab != LessonTab.quiz) _quizStarted = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF38BDF8).withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? const Color(0xFF38BDF8) : const Color(0xFF334155), width: 1.5),
        ),
        child: Row(
          children:[
            Icon(icon, color: isActive ? const Color(0xFF38BDF8) : const Color(0xFF64748B), size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(color: isActive ? const Color(0xFF38BDF8) : const Color(0xFF64748B), fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
            ),
            if (isDone) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16).animate().scale(duration: const Duration(milliseconds: 300)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(CourseLesson lesson, bool isCompleted, int? previousScore, LessonTab currentTab) {
    switch (currentTab) {
      case LessonTab.video:
        return _buildVideoTab(lesson);
      case LessonTab.theory:
        return _buildTheoryTab(lesson);
      case LessonTab.quiz:
        return _buildQuizTab(lesson, isCompleted, previousScore);
    }
  }

  Widget _buildVideoTab(CourseLesson lesson) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children:[
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5), width: 2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: YoutubePlayerBuilder(
                onEnterFullScreen: () {
                  SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
                },
                onExitFullScreen: () {
                  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
                },
                player: YoutubePlayer(
                  controller: _youtubeController!,
                  showVideoProgressIndicator: true,
                  progressIndicatorColor: const Color(0xFF38BDF8),
                  onReady: () {
                    _markStepCompleted('video');
                  },
                ),
                builder: (context, player) {
                  return player;
                },
              ),
            ),
          ).animate().fadeIn(duration: const Duration(milliseconds: 500)).slideY(begin: 0.1),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF334155))),
            child: Row(
              children:[
                const Icon(Icons.info_outline_rounded, color: Color(0xFF94A3B8), size: 24),
                const SizedBox(width: 12),
                Expanded(child: Text("Iltimos, videoni oxirigacha ko'ring va bilimlarni mustahkamlash uchun Nazariya qismiga o'ting.", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8)))),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () {
                _markStepCompleted('video');
                if (_youtubeController!.value.isPlaying) {
                  _youtubeController!.pause();
                }
                setState(() => _activeTab = LessonTab.theory);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              label: const Text("Keyingi: Nazariya", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildTheoryTab(CourseLesson lesson) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children:[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF334155))),
            child: Text(lesson.theory, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, height: 1.8)),
          ).animate().fadeIn(duration: const Duration(milliseconds: 500)).slideX(begin: 0.1),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF334155))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children:[
                Text("Mavzuni o'zlashtirdingizmi?", style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("Bilimingizni sinab ko'rish uchun testga o'ting.", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                const SizedBox(height: 24),
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      _markStepCompleted('theory');
                      setState(() => _activeTab = LessonTab.quiz);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: const Text("Testni boshlash", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildQuizTab(CourseLesson lesson, bool isCompleted, int? previousScore) {
    if (!_quizStarted) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:[
            const SizedBox(height: 20),
            Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: const Color(0xFF38BDF8))), child: const Icon(Icons.emoji_events_rounded, color: Color(0xFF38BDF8), size: 64)).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: const Duration(seconds: 2), begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1)),
            const SizedBox(height: 32),
            Text("Mavzu yuzasidan test", style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 24)),
            const SizedBox(height: 12),
            Text("Ushbu test ${lesson.quiz.length} ta savoldan iborat. Darsni muvaffaqiyatli yakunlash uchun kamida 60% ishlashingiz kerak.", textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5)),
            const SizedBox(height: 32),
            if (previousScore != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 32),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF334155))),
                child: Column(
                  children:[
                    Text("Oxirgi natijangiz:", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                    const SizedBox(height: 8),
                    Text("$previousScore%", style: AppTextStyles.h1.copyWith(color: previousScore >= 60 ? const Color(0xFF10B981) : const Color(0xFFF43F5E), fontSize: 32)),
                  ],
                ),
              ).animate().fadeIn(duration: const Duration(milliseconds: 500)),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => setState(() => _quizStarted = true),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: Text(previousScore != null ? 'Qayta ishlash' : 'Testni Boshlash', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      );
    }

    return QuizViewWidget(
      questions: lesson.quiz,
      onComplete: (score) {
        if (score >= 60) {
          ref.read(courseProgressProvider.notifier).markLessonCompleted(lesson.id);
        }
        ref.read(courseProgressProvider.notifier).saveQuizScore(lesson.id, score);
      },
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;
  _SliverTabBarDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return true;
  }
}