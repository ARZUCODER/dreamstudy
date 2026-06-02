import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_colors.dart';
import '../../theme/theme_provider.dart';

class FuturisticThemeToggle extends ConsumerWidget {
  const FuturisticThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return GestureDetector(
      onTap: () {
        ref.read(themeProvider.notifier).toggleTheme();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 100,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDarkMode ? AppColors.primaryDark : AppColors.background,
          border: Border.all(
            color: isDarkMode
                ? AppColors.primary.withOpacity(0.5)
                : AppColors.surface,
          ),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left: isDarkMode ? 5 : 60,
              top: 5,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDarkMode ? AppColors.primary : AppColors.warning,
                ),
              ),
            ),
            Positioned(
              left: 12,
              top: 8,
              child: Icon(
                Icons.nightlight_round,
                color: isDarkMode ? Colors.white : AppColors.textSecondary,
                size: 24,
              ),
            ),
            Positioned(
              right: 12,
              top: 8,
              child: Icon(
                Icons.wb_sunny_rounded,
                color: isDarkMode ? AppColors.textSecondary : Colors.white,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }
}