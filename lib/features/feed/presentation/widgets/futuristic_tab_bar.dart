import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../providers/feed_provider.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../../core/providers/idle_provider.dart';
import '../../../../core/providers/dnd_provider.dart';

class FuturisticTabBar extends ConsumerWidget {
  final bool isVisible;
  final VoidCallback onTimerRestart;

  const FuturisticTabBar({
    super.key,
    required this.isVisible,
    required this.onTimerRestart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(feedCategoryFilterProvider);
    final activeType = ref.watch(feedTypeFilterProvider);
    final allAvailableCategories = ref.watch(availableCategoriesProvider);

    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);
    final shimmerStyle = ref.watch(dynamicShimmerProvider);
    final shouldAnimate = isAnimEnabled && !isIdle;

    Set<String> filterCategories = {};
    if (allAvailableCategories.hasValue) {
      filterCategories = allAvailableCategories.value!.toSet();
    }
    final List<String> categoryTabs = ['Barchasi', ...filterCategories];

    final colors = shimmerStyle == LogoAnimationStyle.aiThinking
        ? const [Color(0xFFCBD5E1), Color(0xFF38BDF8), Colors.white, Color(0xFF818CF8), Color(0xFFCBD5E1)]
        : const [Color(0xFFCBD5E1), Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Color(0xFFCBD5E1)];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
      height: isVisible ? 110 : 0,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withOpacity(0.7),
                border: const Border(bottom: BorderSide(color: Color(0xFF334155))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _buildTypeTab(ref, 'Barchasi', activeType, shouldAnimate, colors),
                      _buildTypeTab(ref, 'Asosiy', activeType, shouldAnimate, colors),
                      _buildTypeTab(ref, 'Majburiy', activeType, shouldAnimate, colors),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        ...categoryTabs.map((category) {
                          final isSelected = activeFilter == category;
                          Widget chipLabel = Text(category);

                          if (isSelected && shouldAnimate) {
                            chipLabel = chipLabel.animate(onPlay: (c) => c.repeat()).shimmer(duration: const Duration(seconds: 3), colors: colors);
                          }

                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: chipLabel,
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  ref.read(feedCategoryFilterProvider.notifier).state = category;
                                  onTimerRestart();
                                }
                              },
                              selectedColor: const Color(0xFF38BDF8),
                              backgroundColor: const Color(0xFF334155).withOpacity(0.5),
                              labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFFCBD5E1), fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, fontSize: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                                side: BorderSide(color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent, width: 1.5),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: ActionChip(
                            avatar: const Icon(Icons.edit_rounded, color: Color(0xFFF59E0B), size: 16),
                            label: const Text("Fanlar"),
                            onPressed: () => context.push('/onboarding'),
                            backgroundColor: const Color(0xFF334155).withOpacity(0.5),
                            labelStyle: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTab(WidgetRef ref, String title, String activeType, bool shouldAnimate, List<Color> colors) {
    final isSelected = activeType == title;

    Widget titleWidget = Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8), fontWeight: FontWeight.bold, fontSize: 14),
    );

    if (isSelected && shouldAnimate) {
      titleWidget = titleWidget.animate(onPlay: (c) => c.repeat()).shimmer(duration: const Duration(seconds: 3), colors: colors);
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(feedTypeFilterProvider.notifier).state = title;
          onTimerRestart();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent, width: 2)),
          ),
          child: titleWidget,
        ),
      ),
    );
  }
}