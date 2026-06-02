import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/courses_provider.dart';
import '../providers/course_progress_provider.dart';
import '../../data/models/course_models.dart';

class SubjectViewScreen extends ConsumerWidget {
  final String subjectId;
  const SubjectViewScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectAsync = ref.watch(subjectDetailProvider(subjectId));
    final progress = ref.watch(courseProgressProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: subjectAsync.when(
        data: (subject) {
          if (subject == null) {
            return const Center(child: Text("Fan ma'lumotlari topilmadi.", style: TextStyle(color: Colors.white)));
          }

          final completedCount = subject.lessons.where((l) => progress.completedLessons.contains(l.id)).length;
          final subjectProgress = subject.lessons.isEmpty ? 0 : ((completedCount / subject.lessons.length) * 100).round();

          Color mainColor;
          try {
            mainColor = Color(int.parse(subject.color));
          } catch (_) {
            mainColor = const Color(0xFF38BDF8);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                _buildHeader(subject, subjectProgress, mainColor),
                const SizedBox(height: 32),
                Text("Darslar ro'yxati", style: AppTextStyles.h2.copyWith(color: Colors.white, fontSize: 24)),
                const SizedBox(height: 16),
                _buildLessonsList(context, subject, progress, mainColor),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
        error: (e, s) => Center(child: Text("Xatolik: $e", style: const TextStyle(color: Color(0xFFF43F5E)))),
      ),
    );
  }

  Widget _buildHeader(CourseSubject subject, int progress, Color mainColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow:[BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 15))],
      ),
      child: Column(
        children:[
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                color: mainColor.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: mainColor, width: 2),
                boxShadow:[BoxShadow(color: mainColor.withOpacity(0.4), blurRadius: 20, spreadRadius: 5)]
            ),
            child: Center(child: Text(subject.title.substring(0, 1), style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: mainColor))),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05), duration: const Duration(seconds: 2)),
          const SizedBox(height: 24),
          Text(subject.title, style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 28), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(subject.description, textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8))),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF334155))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text("Fan progressi", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                const SizedBox(height: 12),
                Row(
                  children:[
                    Text("$progress%", style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 24)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(value: progress / 100, minHeight: 10, backgroundColor: const Color(0xFF1E293B), valueColor: AlwaysStoppedAnimation(mainColor)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 500)).slideY(begin: -0.2);
  }

  Widget _buildLessonsList(BuildContext context, CourseSubject subject, CourseProgressState progress, Color mainColor) {
    if (subject.lessons.isEmpty) {
      return const Center(child: Text("Hozircha darslar yuklanmagan.", style: TextStyle(color: Color(0xFF94A3B8))));
    }

    return Column(
      children: List.generate(subject.lessons.length, (index) {
        final lesson = subject.lessons[index];
        final isCompleted = progress.completedLessons.contains(lesson.id);
        final isLocked = index > 0 && !progress.completedLessons.contains(subject.lessons[index - 1].id);
        final score = progress.quizScores[lesson.id];

        return GestureDetector(
          onTap: () {
            if (!isLocked) {
              context.push('/courses/subject/${subject.id}/lesson/${lesson.id}');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Avval oldingi darsni yakunlang!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFFF59E0B)));
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isLocked ? const Color(0xFF0F172A).withOpacity(0.5) : const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isLocked ? const Color(0xFF334155).withOpacity(0.5) : const Color(0xFF334155)),
              boxShadow: isLocked ? null :[BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Row(
              children:[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isCompleted ? const Color(0xFF10B981).withOpacity(0.2) : (isLocked ? const Color(0xFF1E293B) : const Color(0xFF38BDF8).withOpacity(0.2)),
                    shape: BoxShape.circle,
                    border: Border.all(color: isCompleted ? const Color(0xFF10B981) : (isLocked ? const Color(0xFF334155) : const Color(0xFF38BDF8))),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_circle_rounded : (isLocked ? Icons.lock_rounded : Icons.play_circle_fill_rounded),
                    color: isCompleted ? const Color(0xFF10B981) : (isLocked ? const Color(0xFF64748B) : const Color(0xFF38BDF8)),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:[
                      Text(lesson.title, style: AppTextStyles.bodyLarge.copyWith(color: isLocked ? const Color(0xFF64748B) : Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(lesson.description, style: AppTextStyles.bodySmall.copyWith(color: isLocked ? const Color(0xFF475569) : const Color(0xFF94A3B8)), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (score != null)
                  Container(
                    margin: const EdgeInsets.only(left: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: score >= 80 ? const Color(0xFF10B981).withOpacity(0.2) : (score >= 60 ? const Color(0xFFF59E0B).withOpacity(0.2) : const Color(0xFFF43F5E).withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: score >= 80 ? const Color(0xFF10B981) : (score >= 60 ? const Color(0xFFF59E0B) : const Color(0xFFF43F5E))),
                    ),
                    child: Text("Test: $score%", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: score >= 80 ? const Color(0xFF34D399) : (score >= 60 ? const Color(0xFFFCD34D) : const Color(0xFFFB7185)))),
                  )
              ],
            ),
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: 200 + (index * 100))).slideX(begin: 0.2);
      }),
    );
  }
}