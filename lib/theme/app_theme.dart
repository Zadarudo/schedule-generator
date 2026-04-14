import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand palette
  static const Color primary = Color(0xFF534AB7);
  static const Color primaryLight = Color(0xFF7F77DD);
  static const Color primarySurface = Color(0xFFEEEDFE);
  static const Color primarySubtle = Color(0xFFAFA9EC);

  static const Color highPriority = Color(0xFFD85A30);
  static const Color highSurface = Color(0xFFFAECE7);
  static const Color medPriority = Color(0xFFBA7517);
  static const Color medSurface = Color(0xFFFAEEDA);
  static const Color lowPriority = Color(0xFF639922);
  static const Color lowSurface = Color(0xFFEAF3DE);

  static const Color breakColor = Color(0xFF7F77DD);
  static const Color breakSurface = Color(0xFFEEEDFE);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: primaryLight,
        surface: const Color(0xFFF6F5FF),
      ),
      textTheme: GoogleFonts.interTextTheme(),
      scaffoldBackgroundColor: const Color(0xFFF3F3F8),
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE8E8F0), width: 0.5),
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD8D8E8), width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD8D8E8), width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          elevation: 0,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primary,
        unselectedItemColor: Color(0xFF888888),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  static Color priorityColor(String priority) {
    switch (priority) {
      case 'high': return highPriority;
      case 'medium': return medPriority;
      case 'low': return lowPriority;
      default: return medPriority;
    }
  }

  static Color prioritySurface(String priority) {
    switch (priority) {
      case 'high': return highSurface;
      case 'medium': return medSurface;
      case 'low': return lowSurface;
      default: return medSurface;
    }
  }
}
