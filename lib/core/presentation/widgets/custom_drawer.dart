import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../features/profile/data/repositories/user_repository_impl.dart';
import '../../providers/animation_provider.dart';
import '../../providers/idle_provider.dart';
import '../../providers/dnd_provider.dart';
import 'glowing_drawer_item.dart';

class CustomDrawer extends ConsumerStatefulWidget {
  const CustomDrawer({super.key});

  @override
  ConsumerState<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends ConsumerState<CustomDrawer> with SingleTickerProviderStateMixin {
  String _appVersion = '';
  late AnimationController _starController;
  bool _isEmailObscured = false;

  @override
  void initState() {
    super.initState();
    _getAppVersion();
    _starController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = 'v${packageInfo.version}';
    });
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  String _obfuscateEmail(String email) {
    if (!_isEmailObscured) return email;

    final parts = email.split('@');
    if (parts.length != 2) return email;

    final namePart = parts[0];
    final domainPart = parts[1];

    if (namePart.length <= 2) {
      return '${namePart.substring(0, 1)}***@$domainPart';
    }

    return '${namePart.substring(0, 2)}***${namePart.substring(namePart.length - 1)}@$domainPart';
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authStateChangesProvider).value;
    final isLoggedIn = authUser != null;

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _starController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _StarsPainter(_starController.value),
                  size: Size.infinite,
                );
              },
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, ref, isLoggedIn),
                    const SizedBox(height: AppSizes.paddingMedium),
                    const Divider(color: Color(0xFF334155), thickness: 1),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            const SizedBox(height: AppSizes.paddingSmall),
                            GlowingDrawerItem(
                              icon: Icons.auto_awesome,
                              title: "AI Test Yaratish",
                              onTap: () {
                                Navigator.pop(context);
                                context.push('/feed/ai-generator');
                              },
                            ),
                            const SizedBox(height: AppSizes.paddingSmall),
                            _buildDrawerItem(context: context, index: 1, icon: Icons.map_rounded, title: "Mavzular", path: '/feed/roadmap'),
                            _buildDrawerItem(context: context, index: 2, icon: Icons.rocket_launch_rounded, title: "Duel Guruh Yaratish", path: '/feed/create-group'),
                            _buildDrawerItem(context: context, index: 3, icon: Icons.folder_special_rounded, title: "Mening Testlarim", path: '/feed/my-tests'),
                            _buildDrawerItem(context: context, index: 4, icon: Icons.satellite_alt_rounded, title: "Duelga qo'shilish", path: '/feed/join'),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: Color(0xFF334155), thickness: 1),
                    if (!isLoggedIn)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLarge),
                        leading: const Icon(Icons.login_rounded, color: Color(0xFF38BDF8)),
                        title: const Text("Tizimga kirish", style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                        onTap: () {
                          Navigator.pop(context);
                          context.go('/welcome');
                        },
                      ),
                    const SizedBox(height: 16),
                    Center(child: Text(_appVersion, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, bool isLoggedIn) {
    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final shimmerStyle = ref.watch(dynamicShimmerProvider);
    final shouldAnimate = isAnimEnabled && !isIdle;

    final aiColors = const [Color(0xFFCBD5E1), Color(0xFF38BDF8), Colors.white, Color(0xFF818CF8), Color(0xFFCBD5E1)];
    final videoColors = const [Color(0xFFCBD5E1), Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Color(0xFFCBD5E1)];
    final premiumColors = const [Color(0xFFFBBF24), Colors.white, Color(0xFFF59E0B), Color(0xFFFBBF24)];

    if (!isLoggedIn) {
      Widget nameWidget = const Text("Noma'lum O'quvchi", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold));
      if (shouldAnimate) {
        nameWidget = nameWidget.animate(onPlay: (c) => c.repeat()).shimmer(
          duration: const Duration(seconds: 4),
          colors: shimmerStyle == LogoAnimationStyle.aiThinking ? aiColors : videoColors,
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLarge),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF818CF8)]),
                boxShadow: [BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.5), blurRadius: 10)],
              ),
              child: const CircleAvatar(
                radius: 24,
                backgroundColor: Color(0xFF1E293B),
                child: Icon(Icons.person_outline, color: Color(0xFF38BDF8), size: 28),
              ),
            ),
            const SizedBox(width: AppSizes.paddingMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                nameWidget,
                const Text("Ro'yxatdan o'tmagan", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              ],
            ),
          ],
        ),
      );
    }

    final userProfileAsync = ref.watch(currentUserProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLarge),
      child: userProfileAsync.when(
        data: (user) {
          if (user == null) return const SizedBox.shrink();
          final displayName = user.displayName ?? user.email.split('@').first;
          final bool isPro = user.premiumExpiresAt != null && user.premiumExpiresAt!.isAfter(DateTime.now());

          Widget nameWidget = Text(displayName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis);

          if (shouldAnimate) {
            nameWidget = nameWidget.animate(onPlay: (c) => c.repeat()).shimmer(
              duration: const Duration(seconds: 3),
              colors: isPro ? premiumColors : (shimmerStyle == LogoAnimationStyle.aiThinking ? aiColors : videoColors),
            );
          }

          return Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isPro
                      ? const LinearGradient(colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)])
                      : const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF818CF8)]),
                  boxShadow: [BoxShadow(color: (isPro ? const Color(0xFFFBBF24) : const Color(0xFF38BDF8)).withOpacity(0.5), blurRadius: 10)],
                ),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF1E293B),
                  backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                  child: user.photoUrl == null ? Text(displayName.substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)) : null,
                ),
              ),
              const SizedBox(width: AppSizes.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: nameWidget),
                        if (isPro) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.star_rounded, color: Color(0xFFFBBF24), size: 18)
                              .animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: const Duration(seconds: 1)),
                        ]
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isEmailObscured = !_isEmailObscured;
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                                _obfuscateEmail(user.email),
                                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                              _isEmailObscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              color: const Color(0xFF64748B),
                              size: 14
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const CircularProgressIndicator(color: Color(0xFF38BDF8)),
        error: (e, s) => const Text("Xatolik", style: TextStyle(color: Colors.red)),
      ),
    );
  }

  Widget _buildDrawerItem({required BuildContext context, required int index, required IconData icon, required String title, required String path}) {
    final currentPath = GoRouterState.of(context).matchedLocation;
    final isSelected = currentPath == path;

    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final shimmerStyle = ref.watch(dynamicShimmerProvider);
    final shouldAnimate = isAnimEnabled && !isIdle;

    final colors = shimmerStyle == LogoAnimationStyle.aiThinking
        ? const [Color(0xFFCBD5E1), Color(0xFF38BDF8), Colors.white, Color(0xFF818CF8), Color(0xFFCBD5E1)]
        : const [Color(0xFFCBD5E1), Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Color(0xFFCBD5E1)];

    Widget titleWidget = Text(
      title,
      style: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFFCBD5E1),
        fontSize: 15,
      ),
    );

    if (shouldAnimate) {
      titleWidget = titleWidget.animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
        delay: Duration(milliseconds: index * 400),
        duration: const Duration(seconds: 4),
        colors: colors,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium, vertical: 4),
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          context.push(path); // push o'rniga context.go ham qilish mumkin
        },
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF38BDF8).withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? const Color(0xFF38BDF8).withOpacity(0.3) : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8)),
              const SizedBox(width: AppSizes.paddingLarge),
              titleWidget,
            ],
          ),
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  final double animationValue;
  _StarsPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final Random random = Random(42);
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < 100; i++) {
      final x = random.nextDouble() * size.width;
      final y = (random.nextDouble() * size.height + (animationValue * size.height)) % size.height;
      final radius = random.nextDouble() * 1.5;
      final opacity = random.nextDouble() * 0.5 + 0.1;

      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}