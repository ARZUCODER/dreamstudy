import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../history/presentation/providers/mistakes_provider.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../providers/ai_diagnostics_provider.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../ai_mentor/presentation/widgets/mentor_markdown.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: userProfileAsync.when(
        data: (user) {
          if (user == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:[
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: const Color(0xFF38BDF8).withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.person_outline_rounded, size: 80, color: Color(0xFF38BDF8)),
                    ).animate().scale(duration: const Duration(milliseconds: 500), curve: Curves.easeOutBack),
                    const SizedBox(height: 24),
                    Text("Siz mehmon rejimidasiz", style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 24)),
                    const SizedBox(height: 12),
                    Text(
                      "O'z natijalaringizni saqlash, reytingda qatnashish va AI Mentordan foydalanish uchun tizimga kiring.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () => context.push('/welcome'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                        child: const Text("Tizimga kirish", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final displayName = user.displayName ?? user.email.split('@').first;
          int premiumDaysLeft = 0;
          if (user.premiumExpiresAt != null && user.premiumExpiresAt!.isAfter(DateTime.now())) {
            premiumDaysLeft = user.premiumExpiresAt!.difference(DateTime.now()).inDays;
          }
          final userStats = ref.watch(userStatsProvider);
          final mistakesCount = userStats['mistakes'] ?? 0;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers:[
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: const Color(0xFF1E293B),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors:[Color(0xFF0F172A), Color(0xFF1E293B)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children:[
                        const SizedBox(height: 50),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: premiumDaysLeft > 0 ? const LinearGradient(colors:[Color(0xFFFBBF24), Color(0xFFF59E0B)]) : const LinearGradient(colors:[Color(0xFF38BDF8), Color(0xFF818CF8)]),
                            boxShadow:[BoxShadow(color: (premiumDaysLeft > 0 ? const Color(0xFFF59E0B) : const Color(0xFF38BDF8)).withOpacity(0.5), blurRadius: 30)],
                          ),
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: const Color(0xFF1E293B),
                            backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                            child: user.photoUrl == null ? Text(displayName.substring(0, 1).toUpperCase(), style: TextStyle(fontSize: 48, color: premiumDaysLeft > 0 ? const Color(0xFFFBBF24) : Colors.white, fontWeight: FontWeight.bold)) : null,
                          ),
                        ).animate().scale(duration: const Duration(milliseconds: 600), curve: Curves.easeOutBack),
                        const SizedBox(height: 20),
                        Text(displayName, style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 26)),
                        if (premiumDaysLeft > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.2), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFFF59E0B))),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children:[
                                const Icon(Icons.star_rounded, color: Color(0xFFFBBF24), size: 20),
                                const SizedBox(width: 8),
                                Text("${AppStrings.premiumUser} ($premiumDaysLeft kun qoldi)", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFFFBBF24), fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )
                        else
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(color: const Color(0xFF334155).withOpacity(0.5), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFF475569))),
                            child: Text("Oddiy ", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8), fontWeight: FontWeight.bold)),
                          )
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:[
                      Row(
                        children:[
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: const Color(0xFFF43F5E).withOpacity(0.3)),
                              ),
                              child: Row(
                                children:[
                                  const Text("🔥", style: TextStyle(fontSize: 36)),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children:[
                                        Text("Olov", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                                        Text("${user.currentStreak} kun", style: AppTextStyles.h1.copyWith(color: const Color(0xFFF43F5E), fontSize: 24)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children:[
                                  Text("Taklif kodi", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                                  const SizedBox(height: 4),
                                  Row(
                                    children:[
                                      Expanded(child: Text(user.referralCode, style: AppTextStyles.h1.copyWith(color: const Color(0xFF38BDF8), fontSize: 20))),
                                      GestureDetector(
                                        onTap: () {
                                          Share.share("Dreamstudy ilovasini yuklab oling! \n🎁 Mening kodim bilan ro'yxatdan o'ting va bepul ${AppStrings.premiumStatus} oling: ${user.referralCode}\nhttps://dreamstudy.uz");
                                        },
                                        child: const Icon(Icons.share_rounded, color: Color(0xFF38BDF8)),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ).animate().slideY(begin: 0.2, duration: const Duration(milliseconds: 400)),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
                        ),
                        child: Row(
                          children:[
                            const Icon(Icons.lightbulb_rounded, color: Color(0xFFF59E0B)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Bitta do'stingiz kodingizdan foydalansa, yana 7 kunlik ${AppStrings.premiumStatus} qozonasiz!",
                                style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFFFCD34D)),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: const Duration(milliseconds: 500)),
                      const SizedBox(height: 40),
                      Text("AI Diagnostika 🤖", style: AppTextStyles.h2.copyWith(color: Colors.white)),
                      const SizedBox(height: 16),
                      _buildAiDiagnosticsCard(context, ref),
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:[
                          Text("Statistikasi", style: AppTextStyles.h2.copyWith(color: Colors.white)),
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFF43F5E), size: 20),
                            onPressed: () => _showResetStatsDialog(context, ref),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children:[
                          _buildStatCard(context, "Yechilgan", "0", Icons.check_circle_rounded, const Color(0xFF10B981)),
                          const SizedBox(width: 16),
                          _buildStatCard(context, "Xatolar", "$mistakesCount", Icons.error_rounded, const Color(0xFFF43F5E)),
                          const SizedBox(width: 16),
                          _buildStatCard(context, "Reyting", "#0", Icons.emoji_events_rounded, const Color(0xFFF59E0B)),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Text("O'zlashtirish", style: AppTextStyles.h2.copyWith(color: Colors.white)),
                      const SizedBox(height: 20),
                      _buildSkillBar("Matematika", 0.0, const Color(0xFF38BDF8)),
                      _buildSkillBar("Tarix", 0.0, const Color(0xFFF59E0B)),
                      _buildSkillBar("Ona tili", 0.0, const Color(0xFF10B981)),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
        error: (_, __) => const Center(child: Text("Xatolik yuz berdi", style: TextStyle(color: Colors.red))),
      ),
    );
  }

  void _showResetStatsDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: const Color(0xFFF43F5E).withOpacity(0.5), width: 2),
          ),
          title: const Text("Statistikani Tozalash", style: TextStyle(color: Color(0xFFF43F5E), fontWeight: FontWeight.bold)),
          content: const Text(
            "Barcha statistika, jumladan yechilgan testlar va xatolar soni nolga tenglashtiriladi. Rozimisiz?",
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
          actions:[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Bekor qilish", style: TextStyle(color: Color(0xFF94A3B8))),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(historyRepositoryProvider).clearHistory();
                ref.invalidate(userStatsProvider);
                ref.invalidate(mistakesProvider);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Statistika tozalandi!"), backgroundColor: Color(0xFF10B981)));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF43F5E)),
              child: const Text("Ha, Tozalash", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAiDiagnosticsCard(BuildContext context, WidgetRef ref) {
    final diagnosticsAsync = ref.watch(aiDiagnosticsProvider);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF818CF8).withOpacity(0.5)),
          boxShadow:[BoxShadow(color: const Color(0xFF818CF8).withOpacity(0.1), blurRadius: 20, spreadRadius: 2)]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Row(
            children:[
              const Icon(Icons.psychology_rounded, color: Color(0xFF818CF8), size: 32),
              const SizedBox(width: 12),
              Text("Shaxsiy AI Mentor tahlili", style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF818CF8), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          diagnosticsAsync.when(
            data: (text) => MentorMarkdown(
              text: text,
              selectable: true,
              textStyle: AppTextStyles.bodyMedium.copyWith(color: Colors.white, height: 1.6),
            ),
            loading: () => const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                LinearProgressIndicator(color: Color(0xFF818CF8)),
                SizedBox(height: 12),
                Text("Natijalaringiz tahlil qilinmoqda...", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              ],
            ),
            error: (e, s) => Text("Tahlilni yuklashda xatolik: $e", style: const TextStyle(color: Color(0xFFF43F5E))),
          ),
        ],
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 600)).slideY(begin: 0.2);
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withOpacity(0.3))
        ),
        child: Column(
          children:[
            Icon(icon, color: color, size: 36).animate().shimmer(delay: const Duration(milliseconds: 1000)),
            const SizedBox(height: 12),
            Text(value, style: AppTextStyles.h1.copyWith(color: color, fontSize: 22)),
            const SizedBox(height: 4),
            Text(title, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
          ],
        ),
      ).animate().slideY(begin: 0.2, duration: const Duration(milliseconds: 400)),
    );
  }

  Widget _buildSkillBar(String title, double percent, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:[
              Text(title, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
              Text("${(percent * 100).toInt()}%", style: AppTextStyles.bodyMedium.copyWith(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 12,
              backgroundColor: const Color(0xFF334155),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ).animate().scaleX(begin: 0, alignment: Alignment.centerLeft, duration: const Duration(milliseconds: 800), curve: Curves.easeOut),
        ],
      ),
    );
  }
}