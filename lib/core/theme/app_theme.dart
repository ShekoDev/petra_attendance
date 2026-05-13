import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Identity: Petra Gold & Dark Green
  static const Color brandColor = Color(0xFFFCC71F); // Added brandColor for global compatibility
  static const Color petraGold = Color(0xFFFCC71F);
  static const Color darkGreen = Color(0xFF1B4332);
  static const Color proGrey = Color(0xFFF8F9FA);
  static const Color darkGrey = Color(0xFF495057);
  static const Color errorColor = Color(0xFFD90429);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: darkGreen,
        primary: darkGreen,
        secondary: petraGold,
        surface: Colors.white,
        onSurface: darkGrey,
        error: errorColor,
      ),
      scaffoldBackgroundColor: proGrey,
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: const TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
        titleLarge: const TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
        titleMedium: const TextStyle(fontWeight: FontWeight.w600, color: darkGrey),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: petraGold,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        color: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: petraGold,
          foregroundColor: darkGreen,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          elevation: 2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: petraGold, width: 2),
        ),
        labelStyle: const TextStyle(color: darkGrey),
      ),
    );
  }
}
