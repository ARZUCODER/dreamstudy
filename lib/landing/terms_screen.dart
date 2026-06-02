import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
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
              children:[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children:[
                    Row(
                      children:[
                        const Icon(Icons.gavel_rounded, color: Color(0xFFF59E0B), size: 32),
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
          color: isActive ? const Color(0xFFF59E0B) : Colors.transparent,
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
          "Foydalanish Shartlari",
          style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w900, color: const Color(0xFFF59E0B)),
        ),
        const SizedBox(height: 12),
        const Text("Kuchga kirish sanasi: 11-Mart, 2026", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 40),
        _buildSection("1. Shartlarni Qabul Qilish", "Dreamstudy tizimidan foydalanish orqali ushbu shartlarga rozi bo'lasiz. Agar qoidalarimizga rozi bo'lmasangiz, iltimos, xizmatdan foydalanmang."),
        _buildSection("2. Xizmat Tavsifi", "Dreamstudy – AI orqali test yaratish, Gemini orqali ishlovchi shaxsiy AI mentor va real vaqt rejimida duellar o'ynash imkoniyatini taqdim etuvchi EdTech platformasidir."),
        _buildSection("3. Foydalanuvchi Majburiyatlari", "Siz ilovadan faqat qonuniy maqsadlarda foydalanishga rozilik bildirasiz. Haqoratli, so'kinish yoki boshqa ta'limga zid materiallarni yuklash taqiqlanadi."),
        _buildSection("4. Premium Ta'riflar", "Ilova qo'shimcha imkoniyatlar uchun Premium obunalarini taqdim etadi. Barcha to'lovlar ishonchli tarzda qayta ishlanadi va obunalar avtomatik yangilanadi (bekor qilinmaguncha)."),
        _buildSection("5. Intellektual Mulk", "Ilovadagi barcha matn, grafika, logotip va dasturiy kod Dreamstudy mulki hisoblanadi va mualliflik huquqi qonunlari bilan himoyalangan."),
        _buildSection("6. Mas'uliyatni Cheklash", "AI (Sun'iy Intellekt) javoblari ba'zida noaniq bo'lishi mumkin. Dreamstudy bevosita yoki bilvosita yuzaga keladigan xatoliklar uchun javobgar emas."),
        _buildSection("7. Shartlarning O'zgarishi", "Biz istalgan vaqt ushbu shartlarni o'zgartirish huquqini o'zida saqlab qolamiz. O'zgarishlardan so'ng ilovadan foydalanish ularni qabul qilganingizni anglatadi."),
        _buildSection("8. Bog'lanish", "Barcha savollar bo'yicha admin@dreamstudy.uz pochtasiga murojaat qiling."),
      ],
    );
  }

  Widget _buildEnContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:[
        SelectableText(
          "Terms of Service",
          style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w900, color: const Color(0xFFF59E0B)),
        ),
        const SizedBox(height: 12),
        const Text("Effective Date: March 11, 2026", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 40),
        _buildSection("1. Acceptance of Terms", "By accessing and using Dreamstudy, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree, please do not use this service."),
        _buildSection("2. Description of Service", "Dreamstudy is an EdTech platform offering AI-generated educational tests, an AI mentor feature powered by Google Gemini, and real-time multiplayer dueling capabilities."),
        _buildSection("3. User Conduct", "You agree to use the Application only for lawful purposes. You are prohibited from posting or transmitting any unlawful, abusive, or profane material."),
        _buildSection("4. Premium Subscriptions", "Dreamstudy offers Premium subscriptions for enhanced features. Payments are handled securely. Subscriptions automatically renew unless canceled by the user."),
        _buildSection("5. Intellectual Property", "All content included on the Application, such as text, graphics, logos, and software, is the property of Dreamstudy and protected by copyright laws."),
        _buildSection("6. Limitation of Liability", "Dreamstudy shall not be liable for any direct or indirect damages. Please note that AI-generated content may occasionally contain inaccuracies."),
        _buildSection("7. Changes to Terms", "We reserve the right to modify or replace these Terms at any time. Your continued use of the Application constitutes your acceptance of the new Terms."),
        _buildSection("8. Contact Information", "If you have any questions about these Terms, please contact us at admin@dreamstudy.uz."),
      ],
    );
  }
}