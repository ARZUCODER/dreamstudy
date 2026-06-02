import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../ai_mentor/presentation/providers/ai_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../feed/data/models/test_set_model.dart';
import '../../../group_duel/data/repositories/group_repository_impl.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../providers/my_tests_provider.dart';

class ShareTestScreen extends ConsumerStatefulWidget {
  final TestSetModel test;
  const ShareTestScreen({super.key, required this.test});

  @override
  ConsumerState<ShareTestScreen> createState() => _ShareTestScreenState();
}

class _ShareTestScreenState extends ConsumerState<ShareTestScreen> {
  bool _isLoading = false;
  String _loadingText = "Iltimos kuting...";
  double _progress = 0;

  void _playSolo() {
    context.pushReplacement('/play-test', extra: widget.test);
  }

  void _createDuelRoom() async {
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authStateChangesProvider).value;
      final userProfile = ref.read(currentUserProvider).value;

      if (user == null || userProfile == null) {
        throw Exception("Foydalanuvchi tizimga kirmagan.");
      }

      final hostName = userProfile.displayName ?? user.email!.split('@').first;

      final joinCode = await ref.read(groupRepositoryProvider).createGroup(
        widget.test,
        user.uid,
        hostName,
      );

      final groupId = await ref.read(groupRepositoryProvider).findGroupIdByCode(joinCode);

      if (groupId != null && mounted) {
        context.pushReplacement('/lobby/$groupId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Xatolik: ${e.toString()}"), backgroundColor: const Color(0xFFF43F5E)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _publishToFeed() async {
    setState(() {
      _isLoading = true;
      _progress = 0;
      _loadingText = "Test ma'lumotlari yuborilmoqda...";
    });

    Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (_progress >= 0.9) {
        timer.cancel();
      } else {
        setState(() => _progress += 0.1);
      }
    });

    try {
      setState(() => _loadingText = "AI tomonidan tekshirilmoqda...");
      final user = ref.read(authStateChangesProvider).value;
      final userProfile = ref.read(currentUserProvider).value;

      String authorName = "O'quvchi";
      if (userProfile != null && userProfile.displayName != null) {
        authorName = userProfile.displayName!;
      } else if (user != null && user.email != null) {
        authorName = user.email!.split('@').first;
      }

      final testJson = json.encode(widget.test.toJson());
      final aiResult = await ref.read(aiRemoteDataSourceProvider).moderateTest(testJson);
      setState(() => _progress = 1.0);

      if (!mounted) return;

      if (aiResult['isApproved'] == true) {
        await ref.read(shareRemoteDataSourceProvider).publishToFeed(widget.test, authorName);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Ajoyib! Sizning testingiz Dreamstudy lentasiga chiqarildi! 🎉"),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 4),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Test rad etildi:\n${aiResult['reason']}"),
            backgroundColor: const Color(0xFFF43F5E),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Xatolik yuz berdi: $e"),
          backgroundColor: const Color(0xFFF43F5E),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text("Testni boshqarish", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              if (_isLoading)
                Column(
                  children:[
                    CircularProgressIndicator(value: _progress, color: const Color(0xFF38BDF8)),
                    const SizedBox(height: 20),
                    Text(_loadingText, style: const TextStyle(color: Color(0xFF94A3B8))),
                  ],
                )
              else ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.rocket_launch_rounded, size: 70, color: Color(0xFF38BDF8)),
                ).animate().scale(duration: const Duration(milliseconds: 500), curve: Curves.easeOutBack),

                const SizedBox(height: 24),
                Text(widget.test.title, style: AppTextStyles.h1.copyWith(color: Colors.white), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  "${widget.test.questions.length} ta savol • ${widget.test.categoryId.toUpperCase()}",
                  style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)),
                ),

                const SizedBox(height: 40),

                _buildActionButton(
                  icon: Icons.person_rounded,
                  title: "O'zim ishlashim uchun",
                  subtitle: "Yakkalik rejimda testni boshlash",
                  color: const Color(0xFF10B981),
                  onTap: _playSolo,
                ).animate().fadeIn(delay: const Duration(milliseconds: 100)).slideY(begin: 0.2),

                const SizedBox(height: 16),

                _buildActionButton(
                  icon: Icons.sports_esports_rounded,
                  title: "Do'stlar bilan Duel o'ynash",
                  subtitle: "Guruh yarating va raqobatlashing",
                  color: const Color(0xFFF59E0B),
                  onTap: _createDuelRoom,
                ).animate().fadeIn(delay: const Duration(milliseconds: 200)).slideY(begin: 0.2),

                const SizedBox(height: 16),

                _buildActionButton(
                  icon: Icons.public_rounded,
                  title: "Ommaga ulashish",
                  subtitle: "Boshqalar ham sizning testingizni ishlashsin",
                  color: const Color(0xFF38BDF8),
                  onTap: _publishToFeed,
                  isOutlined: true,
                ).animate().fadeIn(delay: const Duration(milliseconds: 300)).slideY(begin: 0.2),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    bool isOutlined = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color.withOpacity(0.1),
          border: isOutlined ? Border.all(color: color, width: 2) : Border.all(color: Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children:[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isOutlined ? color.withOpacity(0.1) : color,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isOutlined ? color : Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:[
                  Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: isOutlined ? color : Colors.white)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: const Color(0xFF94A3B8).withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}