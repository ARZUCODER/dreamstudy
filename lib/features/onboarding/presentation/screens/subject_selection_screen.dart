import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../../../../core/router/app_router.dart';
import '../../../feed/presentation/providers/feed_provider.dart';

final availableSubjectsProvider = Provider<List<String>>((ref) {
  return[
    "Matematika", "Fizika", "Kimyo", "Biologiya", "Ona tili", "Tarix", "Ingliz tili", "Geografiya", "Informatika"
  ];
});

final selectedSubjectsProvider = StateProvider<Set<String>>((ref) {
  return {"Matematika", "Ona tili", "Tarix"};
});

final onboardingNotifierProvider = StateNotifierProvider<OnboardingNotifier, AsyncValue<void>>((ref) {
  return OnboardingNotifier(ref);
});

class OnboardingNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  OnboardingNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> completeOnboarding(Set<String> subjects) async {
    state = const AsyncValue.loading();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('local_selected_subjects', subjects.toList());

      final user = _ref.read(authStateChangesProvider).value;
      if (user != null) {
        final dataToUpdate = {
          'selectedSubjects': subjects.toList(),
          'hasCompletedOnboarding': true,
        };
        await _ref.read(userRepositoryProvider).updateUser(user.uid, dataToUpdate);
        _ref.invalidate(currentUserProvider);
      }

      await _ref.read(localOnboardingProvider.notifier).complete();
      _ref.invalidate(rawFeedProvider);

      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

class SubjectSelectionScreen extends ConsumerWidget {
  const SubjectSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableSubjects = ref.watch(availableSubjectsProvider);
    final selectedSubjects = ref.watch(selectedSubjectsProvider);
    final onboardingState = ref.watch(onboardingNotifierProvider);

    ref.listen(onboardingNotifierProvider, (previous, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: const Color(0xFFF43F5E),
          ),
        );
      } else if (next is AsyncData && next.value == null && previous is AsyncLoading) {
        context.go('/courses');
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions:[
          TextButton(
            onPressed: () {
              ref.read(localOnboardingProvider.notifier).complete();
              context.go('/courses');
            },
            child: const Text("O'tkazib yuborish", style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children:[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF38BDF8).withOpacity(0.1),
                    boxShadow:[
                      BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.3), blurRadius: 40, spreadRadius: 10)
                    ]
                ),
                child: const Icon(Icons.explore_rounded, size: 60, color: Color(0xFF38BDF8)),
              ).animate().scale(duration: const Duration(milliseconds: 600), curve: Curves.easeOutBack),

              const SizedBox(height: 24),

              Text(
                  "Dreamstudy xaritasini sozlang",
                  style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 28),
                  textAlign: TextAlign.center
              ).animate().fadeIn(delay: const Duration(milliseconds: 200)),

              const SizedBox(height: 12),

              Text(
                "Asosiy fanlaringizni tanlang. Sizning Lenta qismingiz faqat shu fanlarga oid testlar bilan moslashtiriladi. (Maksimum 5 ta)",
                style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), height: 1.5),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: const Duration(milliseconds: 300)),

              const SizedBox(height: 32),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Wrap(
                    spacing: 12.0,
                    runSpacing: 12.0,
                    alignment: WrapAlignment.center,
                    children: availableSubjects.map((subject) {
                      final isSelected = selectedSubjects.contains(subject);
                      return ChoiceChip(
                        label: Text(subject),
                        selected: isSelected,
                        onSelected: (selected) {
                          final currentSelection = ref.read(selectedSubjectsProvider.notifier).state;
                          if (selected) {
                            if (currentSelection.length < 5) {
                              ref.read(selectedSubjectsProvider.notifier).state = {...currentSelection, subject};
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Maksimum 5 ta fan tanlashingiz mumkin"),
                                    backgroundColor: Color(0xFFF59E0B),
                                  )
                              );
                            }
                          } else {
                            ref.read(selectedSubjectsProvider.notifier).state = currentSelection.difference({subject});
                          }
                        },
                        selectedColor: const Color(0xFF38BDF8),
                        backgroundColor: const Color(0xFF1E293B),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF334155),
                            width: 1.5,
                          ),
                        ),
                      );
                    }).toList(),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)).slideY(begin: 0.2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 24.0, top: 16.0),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors:[Color(0xFF38BDF8), Color(0xFF818CF8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow:[
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onboardingState.isLoading ? null : () {
                      if (selectedSubjects.isNotEmpty) {
                        ref.read(onboardingNotifierProvider.notifier).completeOnboarding(selectedSubjects);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Iltimos, kamida bitta fan tanlang"),
                              backgroundColor: Color(0xFFF43F5E),
                            )
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: onboardingState.isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children:[
                        Text("Sayohatni Boshlash", style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        const Icon(Icons.rocket_launch_rounded, color: Colors.white),
                      ],
                    ),
                  ),
                ).animate().scale(delay: const Duration(milliseconds: 500)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}