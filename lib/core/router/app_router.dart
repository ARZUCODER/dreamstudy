import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

import '../../features/home/presentation/screens/main_shell_screen.dart';
import '../../features/courses/presentation/screens/dashboard_screen.dart';
import '../../features/courses/presentation/screens/subject_view_screen.dart';
import '../../features/courses/presentation/screens/lesson_view_screen.dart';

// YANGI AI MENTOR EKRANI IMPORTI (Papka nomini o'zingizga moslang)
import '../../features/interactive_mentor/presentation/screens/interactive_mentor_screen.dart';

final localOnboardingProvider = StateNotifierProvider<LocalOnboardingNotifier, AsyncValue<bool>>((ref) {
  return LocalOnboardingNotifier();
});

class LocalOnboardingNotifier extends StateNotifier<AsyncValue<bool>> {
  LocalOnboardingNotifier() : super(const AsyncValue.loading()) { _init(); }
  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    state = AsyncValue.data(prefs.getBool('hasCompletedOnboarding') ?? false);
  }
  Future<void> complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasCompletedOnboarding', true);
    state = const AsyncValue.data(true);
  }
}

class AppRouterNotifier extends ChangeNotifier {
  AppRouterNotifier(Ref ref) {
    ref.listen(authStateChangesProvider, (_, __) => notifyListeners());
    ref.listen(localOnboardingProvider, (_, __) => notifyListeners());
  }
}

final GlobalKey<NavigatorState> _appRootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = AppRouterNotifier(ref);

  return GoRouter(
    navigatorKey: _appRootNavigatorKey,
    initialLocation: '/courses',
    refreshListenable: notifier,
    routes:[
      GoRoute(path: '/', redirect: (context, state) => '/courses'),
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const SubjectSelectionScreen()),
      GoRoute(
        path: '/lobby/:id',
        builder: (context, state) => GroupLobbyScreen(groupId: state.pathParameters['id']!),
      ),

      // YANGI AI MENTOR ROUTE (ShellRoute dan tashqarida, full-screen ochilishi uchun)
      GoRoute(
        path: '/ai-mentor-chat',
        builder: (context, state) => const InteractiveMentorScreen(),
      ),

      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShellScreen(child: child),
        routes:[
          GoRoute(
              path: '/courses',
              builder: (context, state) => const DashboardScreen(),
              routes:[
                GoRoute(
                  path: 'subject/:subjectId',
                  builder: (context, state) => SubjectViewScreen(subjectId: state.pathParameters['subjectId']!),
                ),
                GoRoute(
                  path: 'subject/:subjectId/lesson/:lessonId',
                  builder: (context, state) => LessonViewScreen(subjectId: state.pathParameters['subjectId']!, lessonId: state.pathParameters['lessonId']!),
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

      GoRoute(path: '/share', builder: (context, state) => ShareTestScreen(test: state.extra as TestSetModel)),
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
          return Scaffold(backgroundColor: Theme.of(context).scaffoldBackgroundColor, body: SafeArea(bottom: false, child: TestSetView(testSet: test, groupId: groupId)));
        },
      ),
      GoRoute(path: '/play-video', builder: (context, state) => VideoPlayerScreen(video: state.extra as VideoEntity)),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;
      final authState = ref.read(authStateChangesProvider);

      final bool loggedIn = authState.value != null;
      final bool onAuthRoute = path == '/welcome' || path == '/login' || path == '/register';

      if (loggedIn && onAuthRoute) return '/courses';

      final protectedRoutes =['/feed/ai-generator', '/feed/my-tests', '/share', '/feed/create-group', '/profile', '/settings'];
      final isProtectedRoute = protectedRoutes.any((route) => path.startsWith(route));

      if (!loggedIn && isProtectedRoute) return '/welcome';

      return null;
    },
    errorBuilder: (context, state) => const DashboardScreen(),
  );
});