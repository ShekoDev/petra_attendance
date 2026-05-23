import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized Theme configuration for Petra Attendance App.
class AppTheme {
  // Brand Color Tokens
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color accentGold = Color(0xFFF9A825);
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color errorRed = Color(0xFFC62828);
  static const Color textDark = Color(0xFF212121);
  static const Color textGrey = Color(0xFF757575);
  static const Color dividerGrey = Color(0xFFEEEEEE);

  // Legacy Aliases
  static const Color petraGold = accentGold;
  static const Color darkGreen = primaryGreen;
  static const Color proGrey = dividerGrey;
  static const Color primaryDark = primaryGreen;
  static const Color gold = accentGold;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryGreen,
        onPrimary: Colors.white,
        secondary: accentGold,
        onSecondary: Colors.black,
        error: errorRed,
        onError: Colors.white,
        surface: surfaceWhite,
        onSurface: textDark,
        surfaceContainerHighest: dividerGrey,
      ),
      
      // Typography
      textTheme: GoogleFonts.amiriTextTheme().copyWith(
        displayLarge: GoogleFonts.amiri(fontWeight: FontWeight.bold, color: textDark),
        displayMedium: GoogleFonts.amiri(fontWeight: FontWeight.bold, color: textDark),
        titleLarge: GoogleFonts.amiri(fontWeight: FontWeight.bold, color: textDark),
        bodyLarge: GoogleFonts.roboto(color: textDark),
        bodyMedium: GoogleFonts.roboto(color: textDark),
        labelLarge: GoogleFonts.amiri(fontWeight: FontWeight.bold),
      ),

      // Components
      appBarTheme: const AppBarThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: accentGold,
          fontFamily: 'Amiri',
        ),
        iconTheme: IconThemeData(color: accentGold),
      ),

      snackBarTheme: const SnackBarThemeData(
        backgroundColor: textDark,
        contentTextStyle: TextStyle(fontFamily: 'Amiri', color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),

      chipTheme: const ChipThemeData(
        backgroundColor: dividerGrey,
        selectedColor: primaryGreen,
        labelStyle: TextStyle(fontFamily: 'Amiri'),
        secondaryLabelStyle: TextStyle(
          color: Colors.white, 
          fontFamily: 'Amiri'
        ),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20))
        ),
      ),

      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Amiri'),
          elevation: 2,
        ),
      ),

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: dividerGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: dividerGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        labelStyle: const TextStyle(color: textGrey, fontFamily: 'Amiri'),
        hintStyle: TextStyle(color: textGrey.withOpacity(0.6), fontFamily: 'Amiri'),
        prefixIconColor: primaryGreen,
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentGold,
        foregroundColor: primaryGreen,
        shape: CircleBorder(),
      ),

      tabBarTheme: const TabBarThemeData(
        labelColor: accentGold,
        unselectedLabelColor: Colors.white70,
        indicatorColor: accentGold,
        labelStyle: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Amiri'),
        unselectedLabelStyle: TextStyle(fontFamily: 'Amiri'),
      ),

      dividerTheme: const DividerThemeData(
        color: dividerGrey,
        thickness: 1,
        space: 1,
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        titleTextStyle: GoogleFonts.amiri(fontWeight: FontWeight.bold, fontSize: 16, color: textDark),
        subtitleTextStyle: GoogleFonts.roboto(fontSize: 14, color: textGrey),
        iconColor: primaryGreen,
      ),
    );
  }
}
