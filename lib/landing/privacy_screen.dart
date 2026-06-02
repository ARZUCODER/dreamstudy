import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _isUzbek = false;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Container(
          width: isDesktop ? 800 : double.infinity,
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF334155), width: 1.5),
            boxShadow:[
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 15),
              )
            ],
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children:[
                    Row(
                      children:[
                        const Icon(Icons.security_rounded, color: Color(0xFF38BDF8), size: 32),
                        const SizedBox(width: 12),
                        Text(
                          "Dream Study",
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        children:[
                          _langButton("EN", !_isUzbek),
                          _langButton("UZ", _isUzbek),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 24),

                _isUzbek ? _buildUzContent() : _buildEnContent(),

                const SizedBox(height: 40),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 24),

                Center(
                  child: Text(
                    _isUzbek ? "© 2026 Dreamstudy EdTech. Barcha huquqlar himoyalangan." : "© 2026 Dreamstudy EdTech. All rights reserved.",
                    style: GoogleFonts.inter(color: const Color(0xFF64748B), fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _langButton(String text, bool isActive) {
    return InkWell(
      onTap: () => setState(() => _isUzbek = text == "UZ"),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF38BDF8) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : const Color(0xFF94A3B8),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          SelectableText(
            title,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          SelectableText(
            content,
            style: GoogleFonts.inter(
              fontSize: 16,
              height: 1.6,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUzContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:[
        SelectableText(
          "Maxfiylik Siyosati",
          style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w900, color: const Color(0xFF38BDF8)),
        ),
        const SizedBox(height: 12),
        const Text("Kuchga kirish sanasi: 11-Mart, 2026", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 40),
        _buildSection("1. Umumiy Qoidalar", "Dreamstudy (\"ilova\") sizning shaxsiy ma'lumotlaringiz daxlsizligini hurmat qiladi. Ushbu Maxfiylik Siyosati biz qanday ma'lumotlarni to'plashimiz, ulardan qanday foydalanishimiz va ularni qanday himoya qilishimizni tushuntiradi. Ilovadan foydalanish orqali siz ushbu siyosat shartlariga rozilik bildirasiz."),
        _buildSection("2. Biz Yig'adigan Ma'lumotlar Turlari", "Ilova ishlashini ta'minlash va yaxshilash uchun biz bir necha turdagi ma'lumotlarni yig'amiz:\n\n• Hisob qaydnomasi: Ilovada test yaratish, duel o'ynash uchun ro'yxatdan o'tganingizda emailingiz saqlanadi.\n• Profil ma'lumotlari: Google orqali kirsangiz ismingiz saqlanadi.\n• Texnik ma'lumotlar: Firebase orqali anonim texnik xatoliklar yig'iladi."),
        _buildSection("3. Ma'lumotlardan Qanday Foydalanamiz?", "Sizning ma'lumotlaringiz profilingizni sinxronlash, AI tahlil qilish uchun qisqa so'rov yuborish (Gemini) va jonli duellarda raqiblar ro'yxatida ko'rsatish uchun foydalaniladi."),
        _buildSection("4. \"Mehmon\" Rejimi", "Ro'yxatdan o'tmasdan ishlatsangiz, barcha ma'lumotlar faqat o'z qurilmangiz xotirasida (Hive) saqlanadi va bizning serverimizga yuborilmaydi."),
        _buildSection("5. Ma'lumotlar Xavfsizligi", "Biz xavfsizlik uchun Google Firebase himoya qatlamlaridan foydalanamiz, biroq internet tarmog'ida hech narsa 100% kafolatlanmagan."),
        _buildSection("6. Ma'lumotlarni O'chirish", "Ilovaning 'Sozlamalar' qismidan yoki 'admin@dreamstudy.uz' ga xat yozish orqali barcha ma'lumotlaringizni to'liq o'chirishingiz mumkin."),
        _buildSection("7. Bog'lanish", "Email: admin@dreamstudy.uz"),
      ],
    );
  }

  Widget _buildEnContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:[
        SelectableText(
          "Privacy Policy",
          style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w900, color: const Color(0xFF38BDF8)),
        ),
        const SizedBox(height: 12),
        const Text("Effective Date: March 11, 2026", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 40),
        _buildSection("1. General Provisions", "Dreamstudy respects your privacy. This Privacy Policy explains what information we collect, how we use it, and how we protect it. By using the Application, you agree to the terms of this policy."),
        _buildSection("2. Types of Information We Collect", "We collect information to provide and improve the Application:\n\n• Account Information: Your email is stored when you register to use advanced features.\n• Profile Information: Your name is saved if you sign in via Google.\n• Technical Data: Anonymous crash data is collected via Firebase."),
        _buildSection("3. How We Use Your Information", "Your data is used to sync your profile, process anonymous AI analysis requests (Gemini), and display your name in live duels."),
        _buildSection("4. Guest Mode", "If you use the app without registering, all data is stored locally on your device (Hive) and is not sent to our servers."),
        _buildSection("5. Data Security", "We use Google Firebase security layers to protect your data, though no transmission over the internet is 100% secure."),
        _buildSection("6. Data Deletion", "You have the right to completely delete your account and all associated data via the Settings menu or by emailing 'admin@dreamstudy.uz'."),
        _buildSection("7. Contact Us", "Email: admin@dreamstudy.uz"),
      ],
    );
  }
}