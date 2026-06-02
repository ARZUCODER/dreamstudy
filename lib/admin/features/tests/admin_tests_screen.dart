import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/admin_tests_provider.dart';

class AdminTestsScreen extends ConsumerStatefulWidget {
  const AdminTestsScreen({super.key});

  @override
  ConsumerState<AdminTestsScreen> createState() => _AdminTestsScreenState();
}

class _AdminTestsScreenState extends ConsumerState<AdminTestsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  void _showDeleteDialog(String testId, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFFF003C)),
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("TESTNI O'CHIRISH", style: TextStyle(color: Color(0xFFFF003C))),
        content: Text("Rostdan ham ushbu testni butunlay o'chirmoqchimisiz?\n$title\n($testId)", style: const TextStyle(color: Colors.white)),
        actions:[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("BEKOR QILISH", style: TextStyle(color: Color(0xFF00F0FF))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF003C).withOpacity(0.2)),
            onPressed: () {
              ref.read(adminTestsProvider.notifier).deleteTest(testId);
              Navigator.pop(ctx);
            },
            child: const Text("O'CHIRISH", style: TextStyle(color: Color(0xFFFF003C))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final testsState = ref.watch(adminTestsProvider);

    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:[
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:[
                  Text(
                    "OMMAVIY TESTLAR",
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2),
                  ),
                  SizedBox(height: 8),
                  Text("Foydalanuvchilar yaratgan testlarni kuzatish va boshqarish", style: TextStyle(color: Color(0xFF00F0FF), fontSize: 16)),
                ],
              ),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "TEST ID YOKI NOMI ORQALI QIDIRISH...",
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF00F0FF)),
                    filled: true,
                    fillColor: const Color(0xFF111827).withOpacity(0.6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 1),
                    ),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 40),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
                  ),
                  child: testsState.when(
                    data: (tests) {
                      final filteredTests = tests.where((t) {
                        final title = (t['title'] ?? '').toString().toLowerCase();
                        final id = (t['id'] ?? '').toString().toLowerCase();
                        return title.contains(_searchQuery) || id.contains(_searchQuery);
                      }).toList();

                      if (filteredTests.isEmpty) {
                        return const Center(child: Text("TESTLAR TOPILMADI", style: TextStyle(color: Color(0xFF00F0FF))));
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: filteredTests.length,
                        separatorBuilder: (context, index) => Divider(color: const Color(0xFF00F0FF).withOpacity(0.1)),
                        itemBuilder: (context, index) {
                          final test = filteredTests[index];
                          final testId = test['id'] as String;
                          final title = test['title'] ?? "NOMA'LUM NOMI";
                          final author = test['author'] ?? "NOMA'LUM";
                          final isPublic = test['is_public'] == true;

                          int questionCount = 0;
                          if (test['tests'] != null && test['tests'] is List) {
                            questionCount = (test['tests'] as List).length;
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children:[
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    "${index + 1}.",
                                    style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.rectangle,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: isPublic ? const Color(0xFF00F0FF) : const Color(0xFFFCEE0A)),
                                    color: const Color(0xFF070B19).withOpacity(0.8),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isPublic ? Icons.public : Icons.visibility_off,
                                      color: isPublic ? const Color(0xFF00F0FF) : const Color(0xFFFCEE0A),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children:[
                                      Text(
                                        title,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(testId, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontFamily: 'monospace')),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    "@$author",
                                    style: const TextStyle(color: Color(0xFF00F0FF)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text(
                                    "$questionCount ta savol",
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text(
                                    isPublic ? "OMMAVIY" : "YASHIRILGAN",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isPublic ? const Color(0xFF39FF14) : const Color(0xFFFCEE0A),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                Row(
                                  children:[
                                    Tooltip(
                                      message: isPublic ? "Testni yashirish" : "Testni ommaviy qilish",
                                      child: IconButton(
                                        icon: Icon(isPublic ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFFCEE0A)),
                                        onPressed: () => ref.read(adminTestsProvider.notifier).toggleVisibility(testId, isPublic),
                                      ),
                                    ),
                                    Tooltip(
                                      message: "Testni butunlay o'chirish",
                                      child: IconButton(
                                        icon: const Icon(Icons.delete_sweep_rounded, color: Color(0xFFFF003C)),
                                        onPressed: () => _showDeleteDialog(testId, title),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
                    error: (e, s) => Center(child: Text(e.toString(), style: const TextStyle(color: Color(0xFFFF003C)))),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}