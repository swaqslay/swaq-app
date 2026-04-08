import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'swaq_colors.dart';

class SwaqTheme {
  SwaqTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.manropeTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.manrope(
        fontSize: 44,
        fontWeight: FontWeight.w800,
        height: 0.98,
        color: SwaqColors.textPrimary,
      ),
      displayMedium: GoogleFonts.manrope(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        height: 1,
        color: SwaqColors.textPrimary,
      ),
      headlineLarge: GoogleFonts.manrope(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.1,
        color: SwaqColors.textPrimary,
      ),
      titleLarge: GoogleFonts.manrope(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: SwaqColors.textPrimary,
      ),
      bodyLarge: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: SwaqColors.textPrimary,
      ),
      bodyMedium: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: SwaqColors.textSecondary,
      ),
      bodySmall: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: SwaqColors.textTertiary,
      ),
      labelLarge: GoogleFonts.manrope(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: SwaqColors.textPrimary,
      ),
      labelMedium: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: SwaqColors.textTertiary,
      ),
    );

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SwaqColors.bgSecondary,
      colorScheme: const ColorScheme.dark(
        primary: SwaqColors.accentGreen,
        secondary: SwaqColors.accentBlue,
        surface: SwaqColors.bgTertiary,
        error: SwaqColors.danger,
      ),
      textTheme: textTheme,
      dividerColor: SwaqColors.glassBorder,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: SwaqColors.accentGreen,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(color: SwaqColors.textPrimary, size: 20),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: SwaqColors.accentGreen,
        unselectedItemColor: SwaqColors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: SwaqColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.lg),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwaqColors.glassWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.md),
          borderSide: const BorderSide(color: SwaqColors.glassBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.md),
          borderSide: const BorderSide(color: SwaqColors.glassBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.md),
          borderSide: const BorderSide(
            color: SwaqColors.accentGreen,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.md),
          borderSide: const BorderSide(color: SwaqColors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.md),
          borderSide: const BorderSide(color: SwaqColors.danger, width: 1.5),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: SwaqColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: SwaqColors.textTertiary,
        ),
        helperStyle: textTheme.bodySmall,
        prefixIconColor: SwaqColors.textTertiary,
        suffixIconColor: SwaqColors.textTertiary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SwaqColors.accentGreen,
          foregroundColor: SwaqColors.bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SwaqRadii.pill),
          ),
          minimumSize: const Size(double.infinity, 56),
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SwaqColors.textSecondary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 14,
            color: SwaqColors.textSecondary,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SwaqColors.bgOverlay,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: SwaqColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SwaqRadii.md),
        ),
      ),
    );
  }
}
