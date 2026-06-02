import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTheme {
  // Cyberpunk ranglar palitrasi
  static const Color bgColor = Color(0xFF070B19); // Juda to'q ko'k/qora
  static const Color surfaceColor = Color(0xFF111827);
  static const Color primaryNeon = Color(0xFF00F0FF); // Neon Havo rang
  static const Color secondaryNeon = Color(0xFFFF003C); // Neon Qizil/Pushti
  static const Color successNeon = Color(0xFF39FF14); // Neon Yashil
  static const Color warningNeon = Color(0xFFFCEE0A); // Neon Sariq

  static ThemeData get cyberpunkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgColor,
      primaryColor: primaryNeon,
      colorScheme: const ColorScheme.dark(
        primary: primaryNeon,
        secondary: secondaryNeon,
        surface: surfaceColor,
        background: bgColor,
        error: secondaryNeon,
      ),
      textTheme: GoogleFonts.rajdhaniTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.rajdhani(color: primaryNeon, fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.inter(color: Colors.white), // O'qishga qulay bo'lishi uchun inter
        bodyMedium: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: primaryNeon.withOpacity(0.3), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNeon.withOpacity(0.1),
          foregroundColor: primaryNeon,
          side: const BorderSide(color: primaryNeon, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.rajdhani(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.5),
        ).copyWith(
          overlayColor: MaterialStateProperty.all(primaryNeon.withOpacity(0.2)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F172A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryNeon.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryNeon.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryNeon, width: 2),
        ),
        labelStyle: const TextStyle(color: primaryNeon),
      ),
      iconTheme: const IconThemeData(color: primaryNeon),
      dividerTheme: DividerThemeData(color: primaryNeon.withOpacity(0.2), thickness: 1),
    );
  }
}