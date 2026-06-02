import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/admin_login_screen.dart';
import '../../features/auth/providers/admin_auth_provider.dart';
import '../../features/dashboard/admin_dashboard_screen.dart';
import '../../features/shell/admin_shell_screen.dart';
import '../../features/tests/admin_tests_screen.dart';
import '../../features/users/admin_users_screen.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(adminAuthNotifierProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    routes:[
      GoRoute(
        path: '/login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShellScreen(child: child),
        routes:[
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const AdminUsersScreen(),
          ),
          GoRoute(
            path: '/tests',
            builder: (context, state) => const AdminTestsScreen(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull ?? false;
      final isGoingToLogin = state.matchedLocation == '/login';

      if (!isLoggedIn && !isGoingToLogin) {
        return '/login';
      }

      if (isLoggedIn && isGoingToLogin) {
        return '/dashboard';
      }

      return null;
    },
  );
});