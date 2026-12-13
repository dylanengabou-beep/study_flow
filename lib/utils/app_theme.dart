import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Thème global de StudyFlow, construit à partir de AppColors.
class AppTheme {
  AppTheme._();

  static ThemeData get clair {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.fond,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaire,
        primary: AppColors.primaire,
        secondary: AppColors.accent,
        surface: AppColors.carte,
        onSurface: AppColors.texte,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fond,
        foregroundColor: AppColors.texte,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.carte,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
      textTheme: const TextTheme(
        bodySmall: TextStyle(color: AppColors.texteSecondaire),
      ),
    );
  }
}
