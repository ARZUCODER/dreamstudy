import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/providers/animation_provider.dart';
import '../../core/providers/idle_provider.dart';
import '../../core/providers/dnd_provider.dart';
import 'app_router.dart';
import '../../features/ai_generator/presentation/screens/ai_test_generator_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/feed/data/models/test_set_model.dart';
import '../../features/feed/domain/entities/test_set_entity.dart';
import '../../features/feed/presentation/screens/feed_screen.dart';
import '../../features/feed/presentation/screens/roadmap_screen.dart';
import '../../features/feed/presentation/widgets/test_set_view.dart';
import '../../features/group_duel/presentation/screens/create_group_screen.dart';
import '../../features/group_duel/presentation/screens/group_lobby_screen.dart';
import '../../features/my_tests/presentation/screens/join_test_screen.dart';
import '../../features/my_tests/presentation/screens/my_tests_screen.dart';
import '../../features/my_tests/presentation/screens/share_test_screen.dart';
import '../../features/onboarding/presentation/screens/subject_selection_screen.dart';
import '../../features/profile/data/repositories/user_repository_impl.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/videos/domain/entities/video_entity.dart';
import '../../features/videos/presentation/screens/video_player_screen.dart';
import '../../landing/landing_promo_screen.dart';
import '../../landing/privacy_screen.dart';
import '../../landing/terms_screen.dart';
import '../../landing/delete_account_screen.dart';
import '../../features/home/presentation/screens/main_shell_screen.dart';
import '../../features/courses/presentation/screens/dashboard_screen.dart';
import '../../features/courses/presentation/screens/subject_view_screen.dart';
import '../../features/courses/presentation/screens/lesson_view_screen.dart';

final GlobalKey<NavigatorState> _webRootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _webShellNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _appShellNavigatorKey = GlobalKey<NavigatorState>();

final webRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  final userProfileStream = ref.watch(currentUserProvider);

  return GoRouter(
    navigatorKey: _webRootNavigatorKey,
    initialLocation: '/landing',
    routes:[
      ShellRoute(
        navigatorKey: _webShellNavigatorKey,
        builder: (context, state, child) {
          return WebLayout(child: child);
        },
        routes:[
          GoRoute(path: '/landing', builder: (context, state) => const LandingPromoScreen()),
          GoRoute(path: '/privacy', builder: (context, state) => const PrivacyScreen()),
          GoRoute(path: '/terms', builder: (context, state) => const TermsScreen()),
          GoRoute(path: '/delete-account', builder: (context, state) => const DeleteAccountScreen()),
        ],
      ),
      GoRoute(path: '/demo', builder: (context, state) => const FeedScreen()),
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const SubjectSelectionScreen()),
      GoRoute(
        path: '/lobby/:id',
        builder: (context, state) {
          final groupId = state.pathParameters['id']!;
          return GroupLobbyScreen(groupId: groupId);
        },
      ),
      ShellRoute(
        navigatorKey: _appShellNavigatorKey,
        builder: (context, state, child) {
          return MainShellScreen(child: child);
        },
        routes:[
          GoRoute(
              path: '/courses',
              builder: (context, state) => const DashboardScreen(),
              routes:[
                GoRoute(
                  path: 'subject/:subjectId',
                  builder: (context, state) {
                    final subjectId = state.pathParameters['subjectId']!;
                    return SubjectViewScreen(subjectId: subjectId);
                  },
                ),
                GoRoute(
                  path: 'subject/:subjectId/lesson/:lessonId',
                  builder: (context, state) {
                    final subjectId = state.pathParameters['subjectId']!;
                    final lessonId = state.pathParameters['lessonId']!;
                    return LessonViewScreen(subjectId: subjectId, lessonId: lessonId);
                  },
                ),
              ]
          ),
          GoRoute(
            path: '/feed',
            builder: (context, state) => const FeedScreen(),
            routes:[
              GoRoute(path: 'ai-generator', builder: (context, state) => const AiTestGeneratorScreen()),
              GoRoute(path: 'my-tests', builder: (context, state) => const MyTestsScreen()),
              GoRoute(path: 'join', builder: (context, state) => const JoinTestScreen()),
              GoRoute(path: 'roadmap', builder: (context, state) => const RoadmapScreen()),
              GoRoute(path: 'create-group', builder: (context, state) => const CreateGroupScreen()),
            ],
          ),
          GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
          GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: '/share',
        builder: (context, state) {
          final test = state.extra as TestSetModel;
          return ShareTestScreen(test: test);
        },
      ),
      GoRoute(
        path: '/play-test',
        builder: (context, state) {
          TestSetEntity test;
          String? groupId;
          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            test = map['test'] as TestSetEntity;
            groupId = map['groupId'] as String?;
          } else {
            test = state.extra as TestSetEntity;
          }
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(bottom: false, child: TestSetView(testSet: test, groupId: groupId)),
          );
        },
      ),
      GoRoute(
        path: '/play-video',
        builder: (context, state) {
          final video = state.extra as VideoEntity;
          return VideoPlayerScreen(video: video);
        },
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;
      final onboardingAsync = ref.watch(localOnboardingProvider);
      if (onboardingAsync is AsyncLoading) return null;

      final bool loggedIn = authState.value != null;
      if (loggedIn && userProfileStream.isLoading) return null;

      final bool hasCompletedOnboarding = loggedIn
          ? (userProfileStream.value?.hasCompletedOnboarding ?? onboardingAsync.value ?? false)
          : (onboardingAsync.value ?? false);

      if (path == '/landing' || path == '/privacy' || path == '/terms' || path == '/delete-account' || path == '/demo') {
        if (loggedIn && path == '/landing') return '/courses';
        return null;
      }

      if (!loggedIn && (path == '/' || path == '/courses')) {
        return '/landing';
      }

      final bool onOnboardingRoute = path == '/onboarding';
      if (!hasCompletedOnboarding && onOnboardingRoute) return null;
      if (hasCompletedOnboarding && onOnboardingRoute) return '/courses';

      final protectedRoutes =['/feed/ai-generator', '/feed/my-tests', '/share', '/feed/create-group'];
      final isProtectedRoute = protectedRoutes.any((route) => path.startsWith(route));

      if (!loggedIn && isProtectedRoute) return '/welcome';

      final bool onAuthRoute = path == '/welcome' || path == '/login' || path == '/register';
      if (loggedIn && onAuthRoute) return '/courses';

      return null;
    },
    errorBuilder: (context, state) => const LandingPromoScreen(),
  );
});

class WebLayout extends ConsumerWidget {
  final Widget child;
  const WebLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileWeb = MediaQuery.of(context).size.width < 600;
    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final shimmerStyle = ref.watch(dynamicShimmerProvider);

    final shouldAnimate = isAnimEnabled && !isIdle;

    Widget textWidget = Text(
      "DREAM STUDY",
      style: GoogleFonts.cinzelDecorative(
        color: shouldAnimate ? const Color(0xFFCBD5E1) : Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: isMobileWeb ? 18 : 24,
      ),
    );

    if (shouldAnimate) {
      final colors = shimmerStyle == LogoAnimationStyle.aiThinking
          ? const[Color(0xFFCBD5E1), Color(0xFF38BDF8), Colors.white, Color(0xFF818CF8), Color(0xFFCBD5E1)]
          : const[Color(0xFFCBD5E1), Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Color(0xFFCBD5E1)];

      textWidget = textWidget.animate(onPlay: (c) => c.repeat()).shimmer(
        duration: const Duration(seconds: 4),
        colors: colors,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.5),
        toolbarHeight: 70,
        title: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/landing'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children:[
                const Icon(Icons.rocket_launch_rounded, color: Color(0xFF38BDF8), size: 36),
                const SizedBox(width: 10),
                textWidget,
              ],
            ),
          ),
        ),
        actions:[
          TextButton.icon(
            onPressed: () => context.go('/privacy'),
            icon: Icon(Icons.security, size: isMobileWeb ? 20 : 24, color: const Color(0xFF38BDF8)),
            label: isMobileWeb ? const SizedBox.shrink() : const Text("Privacy", style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          TextButton.icon(
            onPressed: () => context.go('/terms'),
            icon: Icon(Icons.gavel_rounded, size: isMobileWeb ? 20 : 24, color: const Color(0xFFF59E0B)),
            label: isMobileWeb ? const SizedBox.shrink() : const Text("Terms", style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () => context.go('/delete-account'),
            icon: const Icon(Icons.person_off_outlined, color: Color(0xFFF43F5E)),
            label: isMobileWeb ? const SizedBox.shrink() : const Text("Delete Account", style: TextStyle(color: Color(0xFFF43F5E), fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFF43F5E)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          SizedBox(width: isMobileWeb ? 10 : 30),
        ],
      ),
      body: child,
    );
  }
}