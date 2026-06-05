import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Mindful design system — warm neutrals + sage accent
class MindfulColors {
  static const bg        = Color(0xFFF4F1EA);
  static const bg2       = Color(0xFFECE7DC);
  static const surface   = Color(0xFFFFFFFF);
  static const surface2  = Color(0xFFFBF9F4);
  static const ink       = Color(0xFF29332C);
  static const ink2      = Color(0xFF5B665E);
  static const ink3      = Color(0xFF8B958C);
  static const accent    = Color(0xFF6B9E7A);   // sage green
  static const accentDeep= Color(0xFF4A7A5A);
  static const accent100 = Color(0xFFDCEDE2);
  static const accent50  = Color(0xFFEFF7F2);

  static const m1 = Color(0xFFD97B61);  // rough — rose
  static const m2 = Color(0xFFE8A855);  // low   — amber
  static const m3 = Color(0xFFCFBE6A);  // okay  — yellow
  static const m4 = Color(0xFF7EB88A);  // good  — sage
  static const m5 = Color(0xFF5BA07A);  // great — green

  static Color moodColor(int level) {
    switch (level) {
      case 1: return m1;
      case 2: return m2;
      case 3: return m3;
      case 4: return m4;
      case 5: return m5;
      default: return ink3;
    }
  }

  static String moodLabel(int level) {
    switch (level) {
      case 1: return 'Rough';
      case 2: return 'Low';
      case 3: return 'Okay';
      case 4: return 'Good';
      case 5: return 'Great';
      default: return '—';
    }
  }
}

class MindfulTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: MindfulColors.bg,
    colorScheme: ColorScheme.light(
      primary: MindfulColors.accent,
      onPrimary: Colors.white,
      surface: MindfulColors.surface,
      onSurface: MindfulColors.ink,
    ),
    textTheme: GoogleFonts.hankenGroteskTextTheme().copyWith(
      displayLarge: GoogleFonts.newsreader(
        fontSize: 34, fontWeight: FontWeight.w500, letterSpacing: -0.5, color: MindfulColors.ink,
      ),
      headlineMedium: GoogleFonts.hankenGrotesk(
        fontSize: 22, fontWeight: FontWeight.w600, color: MindfulColors.ink,
      ),
      titleMedium: GoogleFonts.hankenGrotesk(
        fontSize: 16, fontWeight: FontWeight.w600, color: MindfulColors.ink,
      ),
      bodyMedium: GoogleFonts.hankenGrotesk(
        fontSize: 15, color: MindfulColors.ink2,
      ),
      labelSmall: GoogleFonts.hankenGrotesk(
        fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: MindfulColors.ink3,
      ),
    ),
    cardTheme: CardThemeData(
      color: MindfulColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MindfulColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: MindfulColors.bg2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: MindfulColors.bg2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: MindfulColors.accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: MindfulColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: GoogleFonts.hankenGrotesk(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
  );
}
