import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/my_tests_provider.dart';

class MyTestsScreen extends ConsumerWidget {
  const MyTestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testsState = ref.watch(myTestsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text("Mening Testlarim", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: testsState.when(
        data: (tests) {
          if (tests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children:[
                  const Icon(Icons.folder_open_rounded, size: 80, color: Color(0xFF334155)),
                  const SizedBox(height: 16),
                  Text("Hali testlar yaratilmagan", style: AppTextStyles.h2.copyWith(color: Colors.white)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/ai-generator'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
                    icon: const Icon(Icons.auto_awesome, color: Colors.white),
                    label: const Text("AI orqali test yaratish", style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            );
          }
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: tests.length,
            itemBuilder: (context, index) {
              final test = tests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: const Color(0xFF1E293B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: const Color(0xFF38BDF8).withOpacity(0.3)),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/share', extra: test),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children:[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF38BDF8).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.science_rounded, color: Color(0xFF38BDF8)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children:[
                              Text(test.title, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                children:[
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                    child: Text("${test.questions.length} ta savol", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(test.categoryId.toUpperCase(), style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8)), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                ],
                              )
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Color(0xFFF43F5E)),
                          onPressed: () => ref.read(myTestsProvider.notifier).deleteTest(test.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).slideX();
            },
          );
        },
        error: (e, s) => Center(child: Text(e.toString(), style: const TextStyle(color: Color(0xFFF43F5E)))),
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
      ),
    );
  }
}