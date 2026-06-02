import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'admin/core/router/admin_router.dart';
import 'admin/core/theme/admin_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // Webda /#/ larsiz toza URL uchun

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: DreamstudyAdminApp(),
    ),
  );
}

class DreamstudyAdminApp extends ConsumerWidget {
  const DreamstudyAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: 'Dreamstudy Admin Panel',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark, // Admin doim qorong'u Cyberpunk uslubida bo'ladi
      darkTheme: AdminTheme.cyberpunkTheme,
      routerConfig: router,
    );
  }
}