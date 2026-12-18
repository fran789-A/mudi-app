import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MudiColors {
  MudiColors._();

  static const Color teal = Color(0xFF0D8C92);
  static const Color tealDeep = Color(0xFF0A5F64);
  static const Color graphite = Color(0xFF1C1B19);
  static const Color lavender = Color(0xFF8B6DD3);

  static const Color surfaceSoft = Color(0xFFF6F5F2);
  static const Color arena50 = Color(0xFFFAF9F6);
  static const Color arena100 = Color(0xFFF2ECE3);
  static const Color arena200 = Color(0xFFE7E2DA);
  static const Color arena300 = Color(0xFFC6BCAE);
  static const Color piedra500 = Color(0xFF8C857A);
  static const Color piedra700 = Color(0xFF4A463F);
  static const Color white = Color(0xFFFFFFFF);
}

class MudiTheme {
  MudiTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.dmSans().fontFamily,
      scaffoldBackgroundColor: MudiColors.white,
      colorScheme: const ColorScheme.light(
        primary: MudiColors.teal,
        onPrimary: MudiColors.white,
        secondary: MudiColors.graphite,
        onSecondary: MudiColors.white,
        tertiary: MudiColors.lavender,
        surface: MudiColors.white,
        onSurface: MudiColors.graphite,
        outline: MudiColors.arena200,
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.archivo(
          fontSize: 30,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          color: MudiColors.graphite,
        ),
        headlineMedium: GoogleFonts.archivo(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: MudiColors.graphite,
        ),
        titleLarge: GoogleFonts.archivo(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: MudiColors.graphite,
        ),
        titleMedium: GoogleFonts.dmSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: MudiColors.graphite,
        ),
        bodyLarge: GoogleFonts.dmSans(
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          color: MudiColors.graphite,
        ),
        bodyMedium: GoogleFonts.dmSans(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: MudiColors.piedra700,
        ),
        labelSmall: GoogleFonts.ibmPlexMono(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.4,
          color: MudiColors.piedra500,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MudiColors.white,
        foregroundColor: MudiColors.graphite,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(color: MudiColors.arena200, width: 0.8),
        ),
        titleTextStyle: GoogleFonts.archivo(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: MudiColors.graphite,
        ),
      ),
      cardTheme: CardThemeData(
        color: MudiColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: MudiColors.arena200, width: 0.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MudiColors.graphite,
          foregroundColor: MudiColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MudiColors.graphite,
          side: const BorderSide(color: MudiColors.arena200, width: 0.9),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MudiColors.surfaceSoft,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        labelStyle: GoogleFonts.dmSans(
          fontSize: 12.5,
          color: MudiColors.graphite,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MudiColors.surfaceSoft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: MudiColors.teal, width: 1.2),
        ),
        labelStyle: GoogleFonts.dmSans(
          fontSize: 13,
          color: MudiColors.piedra500,
        ),
        hintStyle: GoogleFonts.dmSans(
          fontSize: 13.5,
          color: MudiColors.piedra500,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: MudiColors.arena200,
        thickness: 0.8,
        space: 1,
      ),
    );
  }
}
