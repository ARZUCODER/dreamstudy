import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import 'youtube_player_stub.dart' if (dart.library.html) 'youtube_player_web.dart';

class LandingPromoScreen extends StatefulWidget {
  const LandingPromoScreen({super.key});

  @override
  State<LandingPromoScreen> createState() => _LandingPromoScreenState();
}

class _LandingPromoScreenState extends State<LandingPromoScreen> {
  final String myShortsVideoId = 'WCzSOMeUxNU';
  bool _isUzbek = false;

  String _t(String en, String uz) => _isUzbek ? uz : en;

  Future<void> _launchDemoVideo() async {
    final Uri url = Uri.parse('https://youtube.com/shorts/$myShortsVideoId');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      floatingActionButton: _buildLangToggle(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children:[
            _buildHeroSection(context, isDesktop),
            _buildMissionSection(isDesktop),
            _buildFeaturesSection(isDesktop),
            _buildBusinessModelSection(isDesktop),
            _buildTeamSection(isDesktop),
            _buildTechStackSection(isDesktop),
            _buildFooter(context, isDesktop),
          ],
        ),
      ),
    );
  }

  Widget _buildLangToggle() {
    return Padding(
      padding: const EdgeInsets.only(top: 24, right: 24),
      child: Container(
        decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF334155), width: 1.5),
            boxShadow:[
              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
            ]
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children:[
            _langButton("EN", !_isUzbek),
            _langButton("UZ", _isUzbek),
          ],
        ),
      ).animate().fadeIn(delay: 500.ms).slideY(begin: -0.5),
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

  Widget _buildHeroSection(BuildContext context, bool isDesktop) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 1200),
      padding: EdgeInsets.only(left: isDesktop ? 40 : 24, right: isDesktop ? 40 : 24, top: isDesktop ? 100 : 80, bottom: isDesktop ? 40 : 40),
      child: Flex(
        direction: isDesktop ? Axis.horizontal : Axis.vertical,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children:[
          Expanded(
            flex: isDesktop ? 1 : 0,
            child: Column(
              crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children:[
                _HoverAnimatedWidget(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children:[
                        const Icon(Icons.auto_awesome, color: Color(0xFF38BDF8), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Powered by Gemini 2.5 Flash AI",
                          style: GoogleFonts.inter(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ).animate().fade(duration: const Duration(milliseconds: 500)).slideY(begin: -0.5),

                const SizedBox(height: 32),
                Text(
                  _t("The Cosmic Power\nof Education", "Ta'limning Koinot\nDarajasidagi Kuchi"),
                  style: GoogleFonts.inter(
                    fontSize: isDesktop ? 64 : 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                    letterSpacing: -1,
                  ),
                  textAlign: isDesktop ? TextAlign.left : TextAlign.center,
                ).animate().fade(delay: const Duration(milliseconds: 200)).slideX(begin: -0.1),

                const SizedBox(height: 24),
                Text(
                  _t(
                      "Dreamstudy is the most innovative EdTech platform in Uzbekistan. Generate tests from images using AI, analyze your mistakes with a personal AI Mentor, and compete with friends in real-time duels.",
                      "Dreamstudy - O'zbekistondagi eng innovatsion EdTech platformasi. AI yordamida rasmdan test yarating, xatolaringizni Mentor orqali tahlil qiling va do'stlaringiz bilan jonli duelda bellashing."
                  ),
                  style: GoogleFonts.inter(
                    fontSize: isDesktop ? 18 : 16,
                    color: const Color(0xFF94A3B8),
                    height: 1.6,
                  ),
                  textAlign: isDesktop ? TextAlign.left : TextAlign.center,
                ).animate().fade(delay: const Duration(milliseconds: 400)),

                const SizedBox(height: 48),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: isDesktop ? WrapAlignment.start : WrapAlignment.center,
                  children:[
                    _HoverAnimatedWidget(
                      onTap: () => context.go('/demo'),
                      scaleFactor: 1.05,
                      glowColor: const Color(0xFF38BDF8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors:[Color(0xFF38BDF8), Color(0xFF818CF8)]),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:[
                            const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:[
                                Text(_t("START YOUR JOURNEY", "HOZIROQ SAYOHATNI BOSHLASH"), style: GoogleFonts.inter(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                                Text(_t("Play Web Demo", "Web Demoni O'ynash"), style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ).animate().scale(delay: const Duration(milliseconds: 500), curve: Curves.elasticOut),

                    _HoverAnimatedWidget(
                      onTap: () => _launchUrl('https://play.google.com/store/apps/details?id=com.arzucoder.dreamstudy.dreamstudy&hl=en'),
                      scaleFactor: 1.05,
                      glowColor: const Color(0xFF10B981),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF10B981), width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:[
                            const Icon(Icons.android_rounded, color: Color(0xFF10B981), size: 28),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:[
                                Text(_t("GET IT ON", "YUKLAB OLISH"), style: GoogleFonts.inter(color: const Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
                                Text("Google Play", style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ).animate().scale(delay: const Duration(milliseconds: 600), curve: Curves.elasticOut),

                    _HoverAnimatedWidget(
                      onTap: () => _launchUrl('https://dreamstudypitchdeck.web.app/'),
                      scaleFactor: 1.05,
                      glowColor: const Color(0xFFF59E0B),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:[
                            const Icon(Icons.co_present_rounded, color: Color(0xFFF59E0B), size: 28),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:[
                                Text(_t("FOR INVESTORS", "SARMOYADORLAR UCHUN"), style: GoogleFonts.inter(color: const Color(0xFFF59E0B), fontSize: 10, fontWeight: FontWeight.bold)),
                                Text("Pitch Deck", style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ).animate().scale(delay: const Duration(milliseconds: 700), curve: Curves.elasticOut),

                    _HoverAnimatedWidget(
                      onTap: _launchDemoVideo,
                      scaleFactor: 1.05,
                      glowColor: const Color(0xFFF472B6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF472B6), width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children:[
                            const Icon(Icons.play_circle_fill_rounded, color: Color(0xFFF472B6), size: 28),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:[
                                Text(_t("SEE MVP IN ACTION", "MVP NI AMALDA KO'RISH"), style: GoogleFonts.inter(color: const Color(0xFFF472B6), fontSize: 10, fontWeight: FontWeight.bold)),
                                Text(_t("Full Video Demo", "To'liq Video Demo"), style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ).animate().scale(delay: const Duration(milliseconds: 800), curve: Curves.elasticOut),
                  ],
                ),
              ],
            ),
          ),

          if (!isDesktop) const SizedBox(height: 80),

          Expanded(
            flex: isDesktop ? 1 : 0,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children:[
                  Container(
                    width: isDesktop ? 450 : 320,
                    height: isDesktop ? 450 : 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors:[const Color(0xFF38BDF8).withOpacity(0.15), const Color(0xFF818CF8).withOpacity(0.15)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(0.9, 0.9), end: const Offset(1.05, 1.05), duration: const Duration(seconds: 3)),

                  _HoverAnimatedWidget(
                    scaleFactor: 1.02,
                    glowColor: const Color(0xFF38BDF8),
                    child: Container(
                      width: isDesktop ? 260 : 230,
                      height: isDesktop ? 520 : 460,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: const Color(0xFF334155), width: 8),
                      ),
                      child: Stack(
                        children:[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: YouTubeShortsPlayer(videoId: myShortsVideoId),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              width: 100,
                              height: 24,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF334155),
                                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(15))
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 800), duration: const Duration(milliseconds: 600)).slideY(begin: 0.1),

                  Positioned(
                    top: isDesktop ? 80 : 20,
                    right: isDesktop ? -20 : -10,
                    child: _HoverAnimatedWidget(
                      scaleFactor: 1.1,
                      glowColor: const Color(0xFFF59E0B),
                      child: _buildFloatingBadge(Icons.satellite_alt_rounded, _t("Live Duels", "Jonli Duellar"), const Color(0xFFF59E0B)),
                    ),
                  ).animate().slideX(begin: 1, delay: const Duration(milliseconds: 1000)),

                  Positioned(
                    bottom: isDesktop ? 80 : 20,
                    left: isDesktop ? -20 : -10,
                    child: _HoverAnimatedWidget(
                      scaleFactor: 1.1,
                      glowColor: const Color(0xFF10B981),
                      child: _buildFloatingBadge(Icons.psychology_rounded, "AI Mentor", const Color(0xFF10B981)),
                    ),
                  ).animate().slideX(begin: -1, delay: const Duration(milliseconds: 1200)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0F172A),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 80),
      child: Column(
        children:[
          Text(_t("Why Dreamstudy?", "Nega aynan Dreamstudy?"), style: GoogleFonts.inter(fontSize: isDesktop ? 36 : 28, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(_t("We are solving the most pressing problems in the local EdTech market.", "Biz O'zbekiston EdTech bozoridagi eng dolzarb muammolarni hal qilmoqdamiz."), style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF94A3B8)), textAlign: TextAlign.center),
          const SizedBox(height: 60),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children:[
              _buildFeatureCard(
                  isDesktop: isDesktop,
                  icon: Icons.money_off_rounded,
                  color: const Color(0xFFF43F5E),
                  title: _t("Solution to Expensive Tutors", "Qimmat ta'limga yechim"),
                  description: _t("Not everyone can afford a private tutor. We provide a highly capable, affordable AI Mentor to every student.", "Hamma ham repetitorga borishga qurbi yetmaydi. Biz har bir o'quvchiga arzon va shaxsiy AI ustoz taqdim etamiz.")
              ),
              _buildFeatureCard(
                  isDesktop: isDesktop,
                  icon: Icons.sports_esports_rounded,
                  color: const Color(0xFF818CF8),
                  title: _t("Against Boring Systems", "Zerikarli tizimga qarshi"),
                  description: _t("Dry memorization exhausts students. Through gamification, we turn learning into an engaging journey.", "Quruq yodlash o'quvchini charchatadi. Geymifikatsiya orqali o'qishni qiziqarli o'yinga aylantiramiz.")
              ),
              _buildFeatureCard(
                  isDesktop: isDesktop,
                  icon: Icons.insights_rounded,
                  color: const Color(0xFF10B981),
                  title: _t("Mistake Analysis", "Xatolar ustida ishlash"),
                  description: _t("Students often memorize without understanding their errors. AI Mentor explains the reasoning behind every mistake.", "O'quvchilar xatosini tushunmasdan yodlaydi. AI Mentor esa har bir xatoni sababi bilan tushuntirib beradi.")
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1E293B),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 80),
      child: Column(
        children:[
          Text(_t("Core AI Services", "Asosiy Sun'iy Intellekt Xizmatlari"), style: GoogleFonts.inter(fontSize: isDesktop ? 36 : 28, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(_t("A 100% reliable educational system built on Google Cloud and Gemini 2.5 Flash.", "Google Cloud va Gemini 2.5 Flash bazasiga qurilgan 100% ishonchli ta'lim tizimi."), style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF94A3B8)), textAlign: TextAlign.center),
          const SizedBox(height: 60),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children:[
              _buildFeatureCard(
                  isDesktop: isDesktop,
                  icon: Icons.document_scanner_rounded,
                  color: const Color(0xFF38BDF8),
                  title: _t("AI Test Generator", "AI Test Yaratuvchi"),
                  description: _t("Upload lecture notes or test images, and our AI will generate entirely new, customized test sets in seconds.", "Ma'ruza matni yoki test rasmini yuklang, sun'iy intellekt bir necha soniyada yangi testlarni shakllantirib beradi.")
              ),
              _buildFeatureCard(
                  isDesktop: isDesktop,
                  icon: Icons.lightbulb_rounded,
                  color: const Color(0xFFF59E0B),
                  title: _t("AI Mentor & Analytics", "AI Mentor va Tahlil"),
                  description: _t("Made a mistake? No problem! The AI Mentor explains where you went wrong and teaches the correct approach in a friendly tone.", "Testda xato qildingizmi? Muammo yo'q! AI Mentor sizga qayerda xato qilganingizni va to'g'ri javobni samimiy tushuntirib beradi.")
              ),
              _buildFeatureCard(
                  isDesktop: isDesktop,
                  icon: Icons.groups_rounded,
                  color: const Color(0xFF10B981),
                  title: _t("Live Group Duels", "Jonli Guruh Duellari"),
                  description: _t("Create a room with friends via Firebase Realtime Database, race against the clock, and climb the leaderboards.", "Firebase Realtime Database orqali o'rtoqlaringiz bilan xona yarating va vaqt bilan raqobatlashib, peshqadamlar ro'yxatiga kiring.")
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessModelSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0F172A),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 80),
      child: Column(
        children:[
          Text(_t("Business Model & Pricing", "Biznes Model va Ta'riflar"), style: GoogleFonts.inter(fontSize: isDesktop ? 36 : 28, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(_t("Affordable and quality education for everyone.", "Hamyonbop va sifatli ta'lim barcha uchun."), style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF94A3B8)), textAlign: TextAlign.center),
          const SizedBox(height: 60),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children:[
              _buildPricingCard(
                isDesktop: isDesktop,
                title: _t("Free User", "Bepul Foydalanuvchi"),
                price: _t("\$0 / month", "\$0 / oy"),
                color: const Color(0xFF38BDF8),
                features: _isUzbek
                    ?["Cheklangan AI test generatsiyasi", "Ommaviy testlarni ishlash", "Jonli duellarda qatnashish"]
                    :["Limited AI test generation", "Access to public feed tests", "Participate in live duels"],
                isPremium: false,
              ),
              _buildPricingCard(
                isDesktop: isDesktop,
                title: _t("Premium Subscriber", "Premium Obunachi"),
                price: _t("\$2.99 / month", "\$2.99 / oy"),
                color: const Color(0xFFF59E0B),
                features: _isUzbek
                    ?["CHEKSIZ AI Mentor yordami", "CHEKSIZ AI test generatsiyasi", "Chuqur AI diagnostika", "Reklamasiz toza interfeys", "Maxsus profil bezaklari"]
                    :["UNLIMITED AI Mentor assistance", "UNLIMITED AI test generation", "Deep AI diagnostics", "Ad-free clean interface", "Exclusive profile badges"],
                isPremium: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard({required bool isDesktop, required String title, required String price, required Color color, required List<String> features, required bool isPremium}) {
    return _HoverAnimatedWidget(
      scaleFactor: 1.03,
      glowColor: color,
      child: Container(
        width: isDesktop ? 380 : double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.5), width: isPremium ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Text(title, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 16),
            Text(price, style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 24),
            const Divider(color: Color(0xFF334155)),
            const SizedBox(height: 24),
            ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                children:[
                  Icon(Icons.check_circle_rounded, color: color, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(f, style: GoogleFonts.inter(fontSize: 15, color: Colors.white))),
                ],
              ),
            )),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => context.go('/register'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPremium ? color : Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color)),
                ),
                child: Text(isPremium ? _t("Subscribe Now", "Obuna bo'lish") : _t("Start for Free", "Bepul boshlash"), style: GoogleFonts.inter(color: isPremium ? Colors.white : color, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTeamSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1E293B),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 80),
      child: Column(
        children:[
          Text(_t("Project Team", "Loyiha Jamoasi"), style: GoogleFonts.inter(fontSize: isDesktop ? 36 : 28, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(_t("Harmony of technical excellence and creative visuals.", "Texnik mukammallik va kreativ vizualning uyg'unligi."), style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF94A3B8)), textAlign: TextAlign.center),
          const SizedBox(height: 60),
          Wrap(
            spacing: 40,
            runSpacing: 40,
            alignment: WrapAlignment.center,
            children:[
              _buildTeamCard(
                isDesktop: isDesktop,
                name: "Mukhammadamin Turakulov",
                role: "Founder, CEO & Full-Stack Engineer",
                color: const Color(0xFF38BDF8),
                icon: Icons.code_rounded,
                linkedinUrl: "https://arzucoder.uz",
              ),
              _buildTeamCard(
                isDesktop: isDesktop,
                name: "Ziyada",
                role: "CMO & Lead UI/UX Designer",
                color: const Color(0xFFF472B6),
                icon: Icons.brush_rounded,
                linkedinUrl: "#",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamCard({required bool isDesktop, required String name, required String role, required Color color, required IconData icon, required String linkedinUrl}) {
    return _HoverAnimatedWidget(
      scaleFactor: 1.05,
      glowColor: color,
      child: Container(
        width: isDesktop ? 350 : double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          children:[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: color.withOpacity(0.5))),
              child: Icon(icon, color: color, size: 40),
            ),
            const SizedBox(height: 24),
            Text(name, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(role, style: GoogleFonts.inter(fontSize: 14, color: color, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _launchUrl(linkedinUrl),
              icon: Icon(Icons.open_in_new_rounded, color: color, size: 18),
              label: Text("Portfolio", style: GoogleFonts.inter(color: color)),
              style: OutlinedButton.styleFrom(side: BorderSide(color: color.withOpacity(0.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            )
          ],
        ),
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 600)).slideY(begin: 0.2);
  }

  Widget _buildTechStackSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 80),
      child: Column(
        children:[
          Text(_t("Modern Technologies", "Zamonaviy Texnologiyalar"), style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 40),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children:[
              _buildTechChip("Flutter", Icons.flutter_dash, const Color(0xFF38BDF8)),
              _buildTechChip("Firebase Auth", Icons.security, const Color(0xFFF59E0B)),
              _buildTechChip("Realtime DB", Icons.bolt_rounded, const Color(0xFF10B981)),
              _buildTechChip("Gemini 2.5 Flash", Icons.auto_awesome, const Color(0xFF818CF8)),
              _buildTechChip("Hive DB", Icons.storage_rounded, const Color(0xFFF43F5E)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTechChip(String name, IconData icon, Color color) {
    return _HoverAnimatedWidget(
      scaleFactor: 1.1,
      glowColor: color,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children:[
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Text(name, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isDesktop) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF020617),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 40),
      child: Column(
        children:[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              const Icon(Icons.rocket_launch_rounded, color: Color(0xFF38BDF8), size: 28),
              const SizedBox(width: 12),
              Text("DREAM STUDY", style: GoogleFonts.cinzelDecorative(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 24),
          SelectableText(
            "admin@dreamstudy.uz",
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: const Color(0xFF38BDF8)),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children:[
              TextButton(onPressed: () => context.go('/privacy'), child: Text("Privacy Policy", style: GoogleFonts.inter(color: const Color(0xFF94A3B8)))),
              TextButton(onPressed: () => context.go('/terms'), child: Text("Terms of Service", style: GoogleFonts.inter(color: const Color(0xFF94A3B8)))),
              TextButton(onPressed: () => context.go('/delete-account'), child: Text("Delete Account", style: GoogleFonts.inter(color: const Color(0xFF94A3B8)))),
            ],
          ),
          const SizedBox(height: 32),
          const Divider(color: Color(0xFF1E293B)),
          const SizedBox(height: 24),
          Text(_t("© 2026 Dreamstudy EdTech. All rights reserved.", "© 2026 Dreamstudy EdTech. Barcha huquqlar himoyalangan."), style: GoogleFonts.inter(color: const Color(0xFF64748B), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildFloatingBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children:[
          Icon(icon, color: color, size: 24).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: const Duration(milliseconds: 800)),
          const SizedBox(width: 12),
          Text(text, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({required bool isDesktop, required IconData icon, required Color color, required String title, required String description}) {
    return _HoverAnimatedWidget(
      scaleFactor: 1.05,
      glowColor: color,
      child: Container(
        width: isDesktop ? 350 : double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 40),
            ),
            const SizedBox(height: 24),
            Text(title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Text(description, style: GoogleFonts.inter(fontSize: 15, color: const Color(0xFF94A3B8), height: 1.6)),
          ],
        ),
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 600)).slideY(begin: 0.2);
  }
}

class _HoverAnimatedWidget extends StatefulWidget {
  final Widget child;
  final double scaleFactor;
  final Color glowColor;
  final VoidCallback? onTap;

  const _HoverAnimatedWidget({
    required this.child,
    this.scaleFactor = 1.05,
    this.glowColor = const Color(0xFF38BDF8),
    this.onTap,
  });

  @override
  State<_HoverAnimatedWidget> createState() => _HoverAnimatedWidgetState();
}

class _HoverAnimatedWidgetState extends State<_HoverAnimatedWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: Matrix4.identity()..scale(_isHovered ? widget.scaleFactor : 1.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: _isHovered
                ?[BoxShadow(color: widget.glowColor.withOpacity(0.4), blurRadius: 30, spreadRadius: 2, offset: const Offset(0, 10))]
                :[BoxShadow(color: widget.glowColor.withOpacity(0.0), blurRadius: 0)],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}