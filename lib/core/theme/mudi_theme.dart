import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MudiColors {
  MudiColors._();

  // Superficies estilo Apple
  static const Color canvas = Color(0xFFF5F5F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sidebarBg = Color(0xFFFBFBFD);
  static const Color fillSoft = Color(0xFFF0F1F5);
  static const Color segmentBg = Color(0xFFE9EBF0);
  static const Color hairline = Color(0x141C1B19);
  static const Color shadowSoft = Color(0x0D000000);
  static const Color shadowLight = Color(0x06000000);

  // Marca MUDI + acentos semánticos
  static const Color teal = Color(0xFF0D8C92);
  static const Color tealDeep = Color(0xFF0A6B70);
  static const Color tealSoft = Color(0x160D8C92);
  static const Color graphite = Color(0xFF1C1B19);
  static const Color lavender = Color(0xFF8B6DD3);
  static const Color skyBlue = Color(0xFF007AFF);
  static const Color danger = Color(0xFFFF3B30);

  // Jerarquía de texto Apple
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color textTertiary = Color(0xFF8E8E93);
  static const Color white = Color(0xFFFFFFFF);
}

class MudiTheme {
  MudiTheme._();

  static ThemeData light() {
    final montserratFamily = GoogleFonts.montserrat().fontFamily;

    return ThemeData(
      useMaterial3: true,
      fontFamily: montserratFamily,
      scaffoldBackgroundColor: MudiColors.canvas,
      splashColor: MudiColors.teal.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      colorScheme: const ColorScheme.light(
        primary: MudiColors.teal,
        onPrimary: MudiColors.white,
        secondary: MudiColors.graphite,
        onSecondary: MudiColors.white,
        tertiary: MudiColors.lavender,
        surface: MudiColors.surface,
        onSurface: MudiColors.graphite,
        outline: MudiColors.hairline,
        error: MudiColors.danger,
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        primaryColor: MudiColors.teal,
        scaffoldBackgroundColor: MudiColors.canvas,
        barBackgroundColor: MudiColors.sidebarBg,
        textTheme: CupertinoTextThemeData(
          textStyle: GoogleFonts.montserrat(
            color: MudiColors.graphite,
            fontSize: 14.5,
          ),
          actionTextStyle: GoogleFonts.montserrat(
            color: MudiColors.teal,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
          navTitleTextStyle: GoogleFonts.montserrat(
            color: MudiColors.graphite,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          navLargeTitleTextStyle: GoogleFonts.montserrat(
            color: MudiColors.graphite,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.montserrat(
          fontSize: 38,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
          color: MudiColors.graphite,
        ),
        displayMedium: GoogleFonts.montserrat(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: MudiColors.graphite,
        ),
        displaySmall: GoogleFonts.montserrat(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: MudiColors.graphite,
        ),
        headlineLarge: GoogleFonts.montserrat(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: MudiColors.graphite,
        ),
        headlineMedium: GoogleFonts.montserrat(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: MudiColors.graphite,
        ),
        headlineSmall: GoogleFonts.montserrat(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: MudiColors.graphite,
        ),
        titleLarge: GoogleFonts.montserrat(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: MudiColors.graphite,
        ),
        titleMedium: GoogleFonts.montserrat(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: MudiColors.graphite,
        ),
        titleSmall: GoogleFonts.montserrat(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: MudiColors.graphite,
        ),
        bodyLarge: GoogleFonts.montserrat(
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          color: MudiColors.graphite,
        ),
        bodyMedium: GoogleFonts.montserrat(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: MudiColors.textSecondary,
        ),
        bodySmall: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: MudiColors.textTertiary,
        ),
        labelLarge: GoogleFonts.montserrat(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: MudiColors.graphite,
        ),
        labelMedium: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MudiColors.textSecondary,
        ),
        labelSmall: GoogleFonts.montserrat(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
          color: MudiColors.textTertiary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MudiColors.canvas,
        foregroundColor: MudiColors.graphite,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.montserrat(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: MudiColors.graphite,
        ),
      ),
      cardTheme: CardThemeData(
        color: MudiColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: MudiColors.hairline, width: 0.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MudiColors.teal,
          foregroundColor: MudiColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MudiColors.graphite,
          backgroundColor: MudiColors.surface,
          side: const BorderSide(color: MudiColors.hairline, width: 0.9),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: MudiColors.teal,
          textStyle: GoogleFonts.montserrat(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MudiColors.fillSoft,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        labelStyle: GoogleFonts.montserrat(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: MudiColors.graphite,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MudiColors.fillSoft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MudiColors.teal, width: 1.5),
        ),
        labelStyle: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: MudiColors.textSecondary,
        ),
        floatingLabelStyle: GoogleFonts.montserrat(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: MudiColors.teal,
        ),
        hintStyle: GoogleFonts.montserrat(
          fontSize: 13.5,
          color: MudiColors.textTertiary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xEB1C1B19),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentTextStyle: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: MudiColors.white,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MudiColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        titleTextStyle: GoogleFonts.montserrat(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: MudiColors.graphite,
        ),
        contentTextStyle: GoogleFonts.montserrat(
          fontSize: 13.5,
          color: MudiColors.textSecondary,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: MudiColors.hairline,
        thickness: 0.7,
        space: 1,
      ),
    );
  }
}
