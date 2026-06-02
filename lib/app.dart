import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/router/web_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

class WebScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class DreamstudyApp extends ConsumerWidget {
  const DreamstudyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    final router = kIsWeb
        ? ref.watch(webRouterProvider)
        : ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Dreamstudy',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
      scrollBehavior: kIsWeb ? WebScrollBehavior() : null,
    );
  }
}