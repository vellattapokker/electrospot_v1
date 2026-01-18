import 'package:flutter/material.dart';

class AppColors {
  // Primary Brand Colors
  static const Color primary = Color(0xFF2E7D32); // Forest Green
  static const Color primaryDark = Color(0xFF1B5E20); // Darker Green
  static const Color primaryLight = Color(0xFF4CAF50); // Lighter Green
  static const Color accent = Color(0xFF00E676); // Green Accent

  // Gradients
  static const List<Color> primaryGradient = [
    primary,
    primaryDark,
    Color(0xFF003300), // Deep Dark Green
  ];
  
  static const List<Color> cardGradient = [
    Color(0x332E7D32), // Primary with opacity
    Color(0x0D2E7D32),
  ];

  // Text Colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Colors.white;

  // Backgrounds
  static const Color background = Colors.white;
  static const Color surface = Color(0xFFF9FAFB);
  
  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.accent,
      ),
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: AppColors.background,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.w300,
          color: AppColors.textPrimary,
          fontFamily: 'Groote',
        ),
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w300,
          color: AppColors.textPrimary,
          fontFamily: 'Groote',
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w300,
          color: AppColors.textPrimary,
          fontFamily: 'Groote',
        ),
        bodyLarge: TextStyle(
          fontSize: 18,
          color: AppColors.textSecondary,
          height: 1.6,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
