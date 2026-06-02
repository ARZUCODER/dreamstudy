import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/auth_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _referralController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref.read(authNotifierProvider.notifier).createUserWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        referralCode: _referralController.text.trim().isEmpty ? null : _referralController.text.trim().toUpperCase(),
      );
      if (success && mounted) {
        context.go('/onboarding');
      }
    }
  }

  void _googleSignUp() async {
    final success = await ref.read(authNotifierProvider.notifier).signInWithGoogle(
        referralCode: _referralController.text.trim().isEmpty ? null : _referralController.text.trim().toUpperCase()
    );
    if (success && mounted) {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(authNotifierProvider, (previous, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString().replaceAll("Exception:", "")),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children:[
          Positioned(
            top: 50,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF818CF8).withOpacity(0.2),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                duration: const Duration(seconds: 4),
                begin: const Offset(1.2, 1.2),
                end: const Offset(0.8, 0.8)),
          ),
          Positioned(
            bottom: -100,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF38BDF8).withOpacity(0.2),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                duration: const Duration(seconds: 5),
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.2, 1.2)),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50.0, sigmaY: 50.0),
            child: Container(
              color: Colors.transparent,
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children:[
                    const SizedBox(height: 60),
                    Text(
                      "Dreamstudy ilovasida ro'yhatdan o'ting",
                      style: AppTextStyles.h1.copyWith(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: const Duration(milliseconds: 200)),
                    const SizedBox(height: 12),
                    Text(
                      "O'zbekistonning eng yaxshi platformasiga qo'shiling.",
                      style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: const Duration(milliseconds: 300)),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.5)),
                          boxShadow:[
                            BoxShadow(
                              color: const Color(0xFFF59E0B).withOpacity(0.1),
                              blurRadius: 15,
                              spreadRadius: 2,
                            )
                          ]
                      ),
                      child: Row(
                        children:[
                          const Text("🚀", style: TextStyle(fontSize: 28)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              "Ro'yxatdan o'ting va sun'iy intellektdan 1 OY BEPUL foydalaning!",
                              style: AppTextStyles.bodySmall.copyWith(
                                color: const Color(0xFFFCD34D),
                                fontWeight: FontWeight.bold,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().scale(delay: const Duration(milliseconds: 400), curve: Curves.easeOutBack),
                    const SizedBox(height: 32),
                    _buildTextField(
                      controller: _emailController,
                      label: "Elektron pochta",
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Iltimos, yaroqli email kiriting';
                        }
                        return null;
                      },
                    ).animate().slideX(begin: -0.2, delay: const Duration(milliseconds: 500)).fadeIn(),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _passwordController,
                      label: "Parol",
                      icon: Icons.lock_outline,
                      obscureText: !_isPasswordVisible,
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Parol kamida 6 belgidan iborat bo\'lishi kerak';
                        }
                        return null;
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                          color: const Color(0xFF94A3B8),
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                    ).animate().slideX(begin: 0.2, delay: const Duration(milliseconds: 600)).fadeIn(),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _confirmPasswordController,
                      label: "Parolni tasdiqlang",
                      icon: Icons.lock_outline,
                      obscureText: !_isPasswordVisible,
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Parollar mos kelmadi';
                        }
                        return null;
                      },
                    ).animate().slideX(begin: -0.2, delay: const Duration(milliseconds: 700)).fadeIn(),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _referralController,
                      label: "Taklif kodi (Ixtiyoriy)",
                      icon: Icons.card_giftcard,
                      textCapitalization: TextCapitalization.characters,
                    ).animate().slideX(begin: 0.2, delay: const Duration(milliseconds: 800)).fadeIn(),
                    const SizedBox(height: 40),
                    Container(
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
                        onPressed: authState.isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: authState.isLoading
                            ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                            : Text(
                          "RO'YXATDAN O'TISH",
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ).animate().scale(delay: const Duration(milliseconds: 900)).fadeIn(),
                    if (!kIsWeb) ...[
                      const SizedBox(height: 16),
                      Container(
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF334155), width: 2),
                          color: const Color(0xFF1E293B).withOpacity(0.5),
                        ),
                        child: OutlinedButton.icon(
                          onPressed: authState.isLoading ? null : _googleSignUp,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.g_mobiledata, size: 36, color: Colors.white),
                          label: Text(
                            "Google orqali ro'yxatdan o'tish",
                            style: AppTextStyles.bodyLarge.copyWith(color: Colors.white),
                          ),
                        ),
                      ).animate().slideY(begin: 0.5, delay: const Duration(milliseconds: 1000)).fadeIn(),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children:[
                        Text(
                          "Akkauntingiz bormi?",
                          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)),
                        ),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: Text(
                            "Tizimga kirish",
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: const Color(0xFF38BDF8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: const Duration(milliseconds: 1100)),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: Icon(icon, color: const Color(0xFF38BDF8)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFF1E293B).withOpacity(0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF334155), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFF43F5E), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFF43F5E), width: 2),
        ),
      ),
      validator: validator,
    );
  }
}