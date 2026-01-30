import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppTheme {
  heritageGreen,
  oceanBlue,
  crimsonRed,
  royalPurple,
  sunsetOrange,
  darkCharcoal,
  tealTurquoise,
}

extension AppThemeExtension on AppTheme {
  String get displayName {
    switch (this) {
      case AppTheme.heritageGreen:
        return 'Heritage Green';
      case AppTheme.oceanBlue:
        return 'Ocean Blue';
      case AppTheme.crimsonRed:
        return 'Crimson Red';
      case AppTheme.royalPurple:
        return 'Royal Purple';
      case AppTheme.sunsetOrange:
        return 'Sunset Orange';
      case AppTheme.darkCharcoal:
        return 'Dark Charcoal';
      case AppTheme.tealTurquoise:
        return 'Teal Turquoise';
    }
  }

  Color get seedColor {
    switch (this) {
      case AppTheme.heritageGreen:
        return const Color(0xFF004D20);
      case AppTheme.oceanBlue:
        return const Color(0xFF006994);
      case AppTheme.crimsonRed:
        return const Color(0xFFDC143C);
      case AppTheme.royalPurple:
        return const Color(0xFF7851A9);
      case AppTheme.sunsetOrange:
        return const Color(0xFFFD5E53);
      case AppTheme.darkCharcoal:
        return const Color(0xFF36454F);
      case AppTheme.tealTurquoise:
        return const Color(0xFF008080);
    }
  }

  Color get secondaryColor {
    switch (this) {
      case AppTheme.heritageGreen:
        return const Color(0xFFD4AF37); // Gold
      case AppTheme.oceanBlue:
        return const Color(0xFF48D1CC); // Medium Turquoise
      case AppTheme.crimsonRed:
        return const Color(0xFFFFD700); // Gold
      case AppTheme.royalPurple:
        return const Color(0xFFE6E6FA); // Lavender
      case AppTheme.sunsetOrange:
        return const Color(0xFFFFDB58); // Mustard
      case AppTheme.darkCharcoal:
        return const Color(0xFFA9A9A9); // Dark Gray
      case AppTheme.tealTurquoise:
        return const Color(0xFFAFEEEE); // Pale Turquoise
    }
  }

  ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      textTheme: GoogleFonts.interTextTheme(),
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        primary: seedColor,
        secondary: secondaryColor,
        surface: const Color(0xFFF9FAFB),
      ),
      scaffoldBackgroundColor: const Color(0xFFF9FAFB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
