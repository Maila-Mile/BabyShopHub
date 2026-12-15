// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/constants/app_colors.dart';
import 'screens/home/home_screen.dart';
import 'services/boutique_store.dart';

void main() {
  runApp(const BabyShopHubApp());
}

class BabyShopHubApp extends StatefulWidget {
  const BabyShopHubApp({super.key});
  @override
  State<BabyShopHubApp> createState() => _BabyShopHubAppState();
}

class _BabyShopHubAppState extends State<BabyShopHubApp> {
  late final BoutiqueStore _store;

  @override
  void initState() {
    super.initState();
    _store = BoutiqueStore();
  }

  @override
  Widget build(BuildContext context) {
    return ShopScope(
      notifier: _store,
      child: MaterialApp(
        title: 'BabyShopHub',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.cloudWhite,
          textTheme: TextTheme(
            displayLarge: GoogleFonts.fredoka(color: AppColors.textPrimary),
            displayMedium: GoogleFonts.fredoka(color: AppColors.textPrimary),
            displaySmall: GoogleFonts.fredoka(color: AppColors.textPrimary),
            headlineMedium: GoogleFonts.fredoka(color: AppColors.textPrimary),
            headlineSmall: GoogleFonts.fredoka(color: AppColors.textPrimary),
            titleLarge: GoogleFonts.fredoka(color: AppColors.textPrimary),
            bodyLarge: GoogleFonts.nunito(color: AppColors.textDark),
            bodyMedium: GoogleFonts.nunito(color: AppColors.textDark),
            bodySmall: GoogleFonts.nunito(color: AppColors.textSecondary),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.royalPurple,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              textStyle: GoogleFonts.nunito(
                  fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.royalPurple,
              side: const BorderSide(color: AppColors.royalPurple, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              textStyle: GoogleFonts.nunito(
                  fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.7),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
            hintStyle: GoogleFonts.nunito(
                color: AppColors.textMuted, fontSize: 14),
            labelStyle: GoogleFonts.nunito(
                color: AppColors.royalPurple, fontWeight: FontWeight.w700),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppColors.borderLight)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppColors.borderLight)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                    color: AppColors.royalPurple, width: 2)),
          ),
        ),
        builder: (context, child) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF5F0FF),
                  Color(0xFFFCE4EC),
                  Color(0xFFEDE7F6),
                ],
              ),
            ),
            child: child,
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}