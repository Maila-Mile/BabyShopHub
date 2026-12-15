import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    final nunitoFamily = GoogleFonts.nunito().fontFamily;
    final fredokaFamily = GoogleFonts.fredoka().fontFamily;

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.softWhite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.royalPurple,
        primary: AppColors.royalPurple,
        onPrimary: AppColors.white,
        secondary: AppColors.bubblegumPink,
        onSecondary: AppColors.deepPurple,
        surface: AppColors.white,
        onSurface: AppColors.textDark,
      ),
      textTheme: base.textTheme
          .apply(
        fontFamily: nunitoFamily,
        bodyColor: AppColors.textDark,
        displayColor: AppColors.deepPurple,
      )
          .copyWith(
        displayLarge: base.textTheme.displayLarge?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
        displayMedium: base.textTheme.displayMedium?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontFamily: fredokaFamily,
          color: AppColors.deepPurple,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.royalPurple,
          foregroundColor: AppColors.white,
          elevation: 3,
          shadowColor: AppColors.royalPurple.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepPurple,
          side: const BorderSide(color: AppColors.royalPurple, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.borderPink),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.borderPink),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(
            color: AppColors.royalPurple,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}