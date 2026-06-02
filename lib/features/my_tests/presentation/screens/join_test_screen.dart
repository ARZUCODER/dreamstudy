import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../group_duel/data/repositories/group_repository_impl.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';

class JoinTestScreen extends ConsumerStatefulWidget {
  const JoinTestScreen({super.key});

  @override
  ConsumerState<JoinTestScreen> createState() => _JoinTestScreenState();
}

class _JoinTestScreenState extends ConsumerState<JoinTestScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;

  void _joinTest() async {
    final code = _codeController.text.trim();
    if (code.length < 6) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authStateChangesProvider).value;
      final userProfile = ref.read(currentUserProvider).value;

      if (user == null || userProfile == null) {
        throw Exception("Foydalanuvchi tizimga kirmagan.");
      }

      final userName = userProfile.displayName ?? user.email!.split('@').first;

      final group = await ref.read(groupRepositoryProvider).joinGroup(
        code,
        user.uid,
        userName,
      );

      if (group != null && mounted) {
        context.pushReplacement('/lobby/${group.groupId}');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Guruh topilmadi yoki o'yin boshlanib bo'lgan."),
            backgroundColor: Color(0xFFF43F5E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Xatolik: ${e.toString()}"),
            backgroundColor: const Color(0xFFF43F5E),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text("Kodni Kiritish", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF38BDF8).withOpacity(0.1),
                    boxShadow:[
                      BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.2), blurRadius: 30, spreadRadius: 5)
                    ]
                ),
                child: const Icon(Icons.satellite_alt_rounded, size: 80, color: Color(0xFF38BDF8))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: -5, end: 5, duration: const Duration(seconds: 2)),
              ),
              const SizedBox(height: 32),
              Text(
                "Duel xonasiga ulanish",
                textAlign: TextAlign.center,
                style: AppTextStyles.h1.copyWith(color: Colors.white),
              ).animate().fadeIn(),
              const SizedBox(height: 12),
              Text(
                "Do'stingiz bergan 6 xonali maxfiy kodni kiriting",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)),
              ).animate().fadeIn(delay: const Duration(milliseconds: 100)),
              const SizedBox(height: 40),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: AppTextStyles.h1.copyWith(fontSize: 32, letterSpacing: 15, color: Colors.white),
                decoration: InputDecoration(
                  counterText: "",
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  hintText: "000000",
                  hintStyle: TextStyle(color: const Color(0xFF94A3B8).withOpacity(0.3)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 2)),
                ),
                onChanged: (v) {
                  if (v.length == 6) _joinTest();
                },
              ).animate().slideY(begin: 0.2, delay: const Duration(milliseconds: 200)),
              const SizedBox(height: 40),
              if (_isLoading)
                const CircularProgressIndicator(color: Color(0xFF38BDF8))
              else
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _joinTest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("O'yinga qo'shilish", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ).animate().scale(delay: const Duration(milliseconds: 300)),
            ],
          ),
        ),
      ),
    );
  }
}