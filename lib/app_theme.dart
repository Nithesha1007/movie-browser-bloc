// lib/app_theme.dart
//
// Centralised dark theme for Movie Explorer.
// Keeping colours and text styles here means you change one file to restyle
// the entire app — no hunting through individual widget files.

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Colours ────────────────────────────────────────────────────────────────
  static const Color background = Color(0xFF0A0E1A);   // deep navy-black
  static const Color surface = Color(0xFF141927);       // card background
  static const Color surfaceAlt = Color(0xFF1C2235);    // elevated surface
  static const Color primary = Color(0xFF6C63FF);       // electric violet
  static const Color primaryLight = Color(0xFF9D97FF);  // lighter violet
  static const Color accent = Color(0xFFFF6584);        // pink-coral accent
  static const Color gold = Color(0xFFFFD166);          // star/rating gold
  static const Color textPrimary = Color(0xFFF0F2FF);   // off-white text
  static const Color textSecondary = Color(0xFF8892B0); // muted lavender-grey
  static const Color chipSelected = Color(0xFF6C63FF);
  static const Color chipUnselected = Color(0xFF1C2235);
  static const Color divider = Color(0xFF232840);

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient cardOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xDD0A0E1A)],
    stops: [0.4, 1.0],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9D97FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Theme data ─────────────────────────────────────────────────────────────
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        background: background,
        onPrimary: Colors.white,
        onBackground: textPrimary,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: textSecondary, fontSize: 12),
      ),
      iconTheme: const IconThemeData(color: textSecondary),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1),
    );
  }
}
