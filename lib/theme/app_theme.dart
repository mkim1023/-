import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // 다크 테마 컬러
  static const darkBg = Color(0xFF0A0A0A);
  static const darkSurface = Color(0xFF1A1A1A);
  static const darkCard = Color(0xFF242424);
  static const neonGreen = Color(0xFF00FF6A);
  static const neonGreenDim = Color(0xFF00CC55);
  static const darkText = Color(0xFFFFFFFF);
  static const darkTextSub = Color(0xFFAAAAAA);

  // 라이트 테마 컬러
  static const lightBg = Color(0xFFF5F5F5);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const primaryGreen = Color(0xFF1DB954);
  static const primaryGreenDark = Color(0xFF179A43);
  static const lightText = Color(0xFF111111);
  static const lightTextSub = Color(0xFF666666);

  // 공통 컬러
  static const error = Color(0xFFFF4444);
  static const warning = Color(0xFFFFAA00);
  static const info = Color(0xFF3399FF);
  static const gold = Color(0xFFFFD700);
  static const silver = Color(0xFFC0C0C0);
  static const bronze = Color(0xFFCD7F32);
  static const diamond = Color(0xFF00BFFF);

  // 포지션 컬러
  static const posGK = Color(0xFFFF6B35);
  static const posDEF = Color(0xFF3399FF);
  static const posMID = Color(0xFF9B59B6);
  static const posFWD = Color(0xFFFF4444);
}

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBg,
    primaryColor: AppColors.neonGreen,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.neonGreen,
      secondary: AppColors.neonGreenDim,
      surface: AppColors.darkSurface,
      error: AppColors.error,
    ),
    textTheme: GoogleFonts.notoSansKrTextTheme(
      const TextTheme(
        displayLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w900),
        displayMedium: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w800),
        bodyLarge: TextStyle(color: AppColors.darkText),
        bodyMedium: TextStyle(color: AppColors.darkTextSub),
        labelLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBg,
      foregroundColor: AppColors.darkText,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      selectedItemColor: AppColors.neonGreen,
      unselectedItemColor: AppColors.darkTextSub,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.neonGreen,
        foregroundColor: AppColors.darkBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.neonGreen, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.darkTextSub),
      hintStyle: const TextStyle(color: AppColors.darkTextSub),
    ),
    dividerColor: AppColors.darkCard,
    iconTheme: const IconThemeData(color: AppColors.darkText),
  );

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBg,
    primaryColor: AppColors.primaryGreen,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryGreen,
      secondary: AppColors.primaryGreenDark,
      surface: AppColors.lightSurface,
      error: AppColors.error,
    ),
    textTheme: GoogleFonts.notoSansKrTextTheme(
      const TextTheme(
        displayLarge: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w900),
        displayMedium: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w800),
        bodyLarge: TextStyle(color: AppColors.lightText),
        bodyMedium: TextStyle(color: AppColors.lightTextSub),
        labelLarge: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w700),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.lightSurface,
      foregroundColor: AppColors.lightText,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: AppColors.lightCard,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightSurface,
      selectedItemColor: AppColors.primaryGreen,
      unselectedItemColor: AppColors.lightTextSub,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.lightTextSub),
      hintStyle: const TextStyle(color: AppColors.lightTextSub),
    ),
    dividerColor: const Color(0xFFEEEEEE),
    iconTheme: const IconThemeData(color: AppColors.lightText),
  );
}
