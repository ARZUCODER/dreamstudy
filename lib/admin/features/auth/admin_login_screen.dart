import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/cyberpunk_background.dart';
import 'providers/admin_auth_provider.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('admin_email');
    final savedPassword = prefs.getString('admin_password');
    if (savedEmail != null && savedPassword != null) {
      setState(() {
        _emailController.text = savedEmail;
        _passwordController.text = savedPassword;
        _rememberMe = true;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _authenticate() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('admin_email', email);
      await prefs.setString('admin_password', password);
    } else {
      await prefs.remove('admin_email');
      await prefs.remove('admin_password');
    }

    await ref.read(adminAuthNotifierProvider.notifier).login(email, password);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<bool>>(adminAuthNotifierProvider, (previous, next) {
      next.when(
        data: (isLoggedIn) {
          if (isLoggedIn) {
            context.go('/dashboard');
          }
        },
        error: (err, stack) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err.toString().replaceAll("Exception: ", "")),
              backgroundColor: const Color(0xFFFF003C),
            ),
          );
        },
        loading: () {},
      );
    });

    final authState = ref.watch(adminAuthNotifierProvider);

    return Scaffold(
      body: Stack(
        children:[
          const CyberpunkBackground(),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: 400,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.5), width: 1.5),
                    boxShadow: const[
                      BoxShadow(
                        color: Color(0x3300F0FF),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:[
                      const Icon(Icons.admin_panel_settings, color: Color(0xFF00F0FF), size: 64),
                      const SizedBox(height: 24),
                      const Text(
                        "TIZIMGA KIRISH",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "FAQAT MAXSUS XODIMLAR UCHUN",
                        style: TextStyle(color: Color(0xFFFF003C), fontSize: 12, letterSpacing: 2),
                      ),
                      const SizedBox(height: 40),
                      TextField(
                        controller: _emailController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "ADMIN EMAIL",
                          prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF00F0FF)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: const Color(0xFF00F0FF).withOpacity(0.5)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _passwordController,
                        obscureText: _isObscure,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "MAXFIY PAROL",
                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF00F0FF)),
                          suffixIcon: IconButton(
                            icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility, color: const Color(0xFF00F0FF)),
                            onPressed: () {
                              setState(() {
                                _isObscure = !_isObscure;
                              });
                            },
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: const Color(0xFF00F0FF).withOpacity(0.5)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children:[
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (val) {
                              setState(() {
                                _rememberMe = val ?? false;
                              });
                            },
                            activeColor: const Color(0xFF00F0FF),
                            checkColor: const Color(0xFF070B19),
                            side: const BorderSide(color: Color(0xFF00F0FF), width: 1.5),
                          ),
                          const Text(
                            "Ma'lumotlarni eslab qolish",
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: authState.isLoading ? null : _authenticate,
                          child: authState.isLoading
                              ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Color(0xFF00F0FF), strokeWidth: 2),
                          )
                              : const Text("TIZIMGA ULANISH"),
                        ),
                      ),
                    ],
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