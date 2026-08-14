import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF7F5EE); // Warm Off-White
  static const Color surface = Color(0xFFFFFDF7);    // Soft Cream
  static const Color surfaceLight = Color(0xFFF0EDE4);
  static const Color cardBorder = Color(0xFFD9DED6);  // Subtle border

  static const Color primary = Color(0xFF285943);    // Deep Forest Green
  static const Color primaryDark = Color(0xFF1E4332);
  static const Color secondary = Color(0xFF5F8D4E);  // Leaf Green
  static const Color accent = Color(0xFFD6A84F);     // Mustard / Harvest Gold

  static const Color verified = Color(0xFF3F7D4A);   // Natural Green
  static const Color success = Color(0xFF3F7D4A);
  static const Color warning = Color(0xFFC98A2E);    // Amber
  static const Color danger = Color(0xFFB84A3A);     // Brick Red
  static const Color neutral = Color(0xFF68736B);

  static const Color textPrimary = Color(0xFF26332D);   // Charcoal
  static const Color textSecondary = Color(0xFF68736B); // Muted Olive Gray
  static const Color textMuted = Color(0xFF88948B);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.white),
        actionsIconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}
