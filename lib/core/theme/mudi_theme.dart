import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MudiColors {
  MudiColors._();

  // Colores de marca (Brand Book pág. 23)
  static const Color teal = Color(0xFF0D8C92);
  static const Color tealDeep = Color(0xFF0A5F64);
  static const Color graphite = Color(0xFF1C1B19);
  static const Color lavender = Color(0xFF8B6DD3);

  // Neutros cálidos (Brand Book pág. 24)
  static const Color arena50 = Color(0xFFFBF8F3);
  static const Color arena100 = Color(0xFFF2ECE3);
  static const Color arena200 = Color(0xFFE2DACE);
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
      scaffoldBackgroundColor: MudiColors.arena50,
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
          fontSize: 31,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          color: MudiColors.graphite,
        ),
        headlineMedium: GoogleFonts.archivo(
          fontSize: 25,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: MudiColors.graphite,
        ),
        titleLarge: GoogleFonts.archivo(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: MudiColors.graphite,
        ),
        titleMedium: GoogleFonts.dmSans(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: MudiColors.graphite,
        ),
        bodyLarge: GoogleFonts.dmSans(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: MudiColors.graphite,
        ),
        bodyMedium: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: MudiColors.piedra700,
        ),
        labelSmall: GoogleFonts.ibmPlexMono(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.2,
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
          bottom: BorderSide(color: MudiColors.arena200, width: 1),
        ),
        titleTextStyle: GoogleFonts.archivo(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: MudiColors.graphite,
        ),
      ),
      cardTheme: const CardThemeData(
        color: MudiColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: MudiColors.arena200, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MudiColors.teal,
          foregroundColor: MudiColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MudiColors.graphite,
          side: const BorderSide(color: MudiColors.arena200, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MudiColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: MudiColors.arena200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: MudiColors.arena200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: MudiColors.teal, width: 1.5),
        ),
        labelStyle: GoogleFonts.dmSans(
          fontSize: 13,
          color: MudiColors.piedra500,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: MudiColors.arena200,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
