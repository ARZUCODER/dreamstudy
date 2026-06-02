import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../../../history/presentation/providers/mistakes_provider.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_text_styles.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(currentUserProvider).value;
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
        title: Text("Sozlamalar", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFF334155), height: 1),
        ),
      ),
      body: Stack(
        children:[
          ListView(
            padding: const EdgeInsets.all(24.0),
            physics: const BouncingScrollPhysics(),
            children:[
              if (userProfile != null && userProfile.premiumExpiresAt != null && userProfile.premiumExpiresAt!.isAfter(DateTime.now()))
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors:[Color(0xFFF59E0B), Color(0xFFD97706)]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow:[BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: Row(
                    children:[
                      const Icon(Icons.star_rounded, color: Colors.white, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children:[
                            const Text("PREMIUM FOYDALANUVCHI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("Ta'rifingiz tugashiga ${userProfile.premiumExpiresAt!.difference(DateTime.now()).inDays} kun qoldi.", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),

              _buildSectionTitle("AKKAUNT VA FANLAR"),
              _buildCard([
                _buildTile(icon: Icons.school_rounded, iconColor: const Color(0xFF38BDF8), title: "Mening fanlarimni o'zgartirish", onTap: () => context.push('/onboarding')),
              ]),

              _buildSectionTitle("MA'LUMOTLAR VA TARIX"),
              _buildCard([
                _buildTile(icon: Icons.delete_sweep_rounded, iconColor: const Color(0xFF10B981), title: "Testlar tarixini tozalash", onTap: () => _showClearHistoryDialog(context, ref)),
              ]),

              _buildSectionTitle("QO'SHIMCHA"),
              _buildCard([
                _buildTile(icon: Icons.privacy_tip_rounded, iconColor: const Color(0xFF94A3B8), title: "Maxfiylik siyosati", onTap: () => context.push('/privacy')),
              ]),

              if (ref.watch(authStateChangesProvider).value != null) ...[
                _buildSectionTitle("XAVFLI HUDUD"),
                _buildCard([
                  _buildTile(icon: Icons.logout_rounded, iconColor: const Color(0xFFF59E0B), title: "Tizimdan chiqish", textColor: const Color(0xFFF59E0B), onTap: () => ref.read(authNotifierProvider.notifier).signOut()),
                  _buildTile(icon: Icons.person_off_rounded, iconColor: const Color(0xFFF43F5E), title: "Hisobni butunlay o'chirish", textColor: const Color(0xFFF43F5E), onTap: () => _showDeleteAccountDialog(context, ref), showBorder: false),
                ]),
              ],
              const SizedBox(height: 120),
            ],
          ),
          if (authState.isLoading)
            Container(color: const Color(0xFF0F172A).withOpacity(0.8), child: const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))))
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 24, bottom: 8),
      child: Text(title, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF334155)),
          boxShadow:[BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTile({required IconData icon, required Color iconColor, required String title, Widget? trailing, VoidCallback? onTap, Color? textColor, bool showBorder = true}) {
    return Container(
      decoration: BoxDecoration(border: showBorder ? const Border(bottom: BorderSide(color: Color(0xFF334155))) : null),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 20)),
        title: Text(title, style: TextStyle(color: textColor ?? Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
        onTap: onTap,
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Tarixni tozalash", style: TextStyle(color: Colors.white)),
        content: const Text("Barcha test natijalari o'chiriladi. Rozimisiz?", style: TextStyle(color: Color(0xFF94A3B8))),
        actions:[
          TextButton(child: const Text("Bekor qilish", style: TextStyle(color: Color(0xFF94A3B8))), onPressed: () => Navigator.of(ctx).pop()),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF43F5E)),
            child: const Text("O'chirish", style: TextStyle(color: Colors.white)),
            onPressed: () async {
              await ref.read(historyRepositoryProvider).clearHistory();
              ref.invalidate(mistakesProvider);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Hisobni o'chirish", style: TextStyle(color: Color(0xFFF43F5E))),
        content: const Text("Barcha ma'lumotlaringiz butunlay o'chiriladi. Haqiqatan ham hisobni o'chirmoqchimisiz?", style: TextStyle(color: Color(0xFF94A3B8))),
        actions:[
          TextButton(child: const Text("Bekor qilish", style: TextStyle(color: Color(0xFF94A3B8))), onPressed: () => Navigator.of(ctx).pop()),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF43F5E)),
            child: const Text("Ha, O'chirish", style: TextStyle(color: Colors.white)),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final success = await ref.read(authNotifierProvider.notifier).deleteAccount();
              if (success && context.mounted) context.go('/welcome');
            },
          ),
        ],
      ),
    );
  }
}