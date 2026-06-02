import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  Future<void> _sendDeletionEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@dreamstudy.uz',
      queryParameters: {
        'subject': 'Account Deletion Request',
        'body': 'Iltimos, mening hisobimni va barcha ma\'lumotlarimni o\'chiring.\n\nMening elektron pochtam:[Emailingizni yozing]\nUID: [Agar bilsangiz yozing]'
      },
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Container(
          width: isDesktop ? 600 : double.infinity,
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children:[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF43F5E).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.no_accounts_rounded, size: 80, color: Color(0xFFF43F5E)),
                ),
                const SizedBox(height: 24),
                Text(
                  "Hisobni O'chirish",
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  "Dreamstudy ilovasidagi akkauntingizni va barcha ma'lumotlaringizni o'chirish bo'yicha yo'riqnoma:\n\n"
                      "Siz o'z hisobingizni ikki usulda o'chirishingiz mumkin:",
                  style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF94A3B8), height: 1.6),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                _buildInstructionCard(
                  title: "1-usul: Ilova orqali (Avtomatik)",
                  desc: "Ilovani oching -> O'quvchi Kabineti yoki Sozlamalar menyusiga kiring -> Eng pastdagi 'Hisobni butunlay o'chirish' tugmasini bosing.",
                  icon: Icons.smartphone_rounded,
                ),
                const SizedBox(height: 16),
                _buildInstructionCard(
                  title: "2-usul: Qo'llab-quvvatlash jamoasi orqali",
                  desc: "Agar ilovani o'chirib yuborgan bo'lsangiz, bizga elektron xat yozish orqali hisobingizni o'chirishni talab qilishingiz mumkin. Biz 7 ish kuni ichida ma'lumotlaringizni butunlay o'chiramiz.",
                  icon: Icons.mark_email_read_rounded,
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF43F5E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _sendDeletionEmail,
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                    label: Text("Email yuborish (Request Deletion)", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionCard({required String title, required String desc, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF38BDF8), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                const SizedBox(height: 8),
                Text(desc, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF94A3B8), height: 1.5)),
              ],
            ),
          )
        ],
      ),
    );
  }
}