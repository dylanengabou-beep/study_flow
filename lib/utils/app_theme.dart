import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Thème global : appliqué automatiquement à tous les écrans.
class AppTheme {
  AppTheme._();

  static ThemeData get clair => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaire,
          primary: AppColors.primaire,
          secondary: AppColors.accent,
        ),
        scaffoldBackgroundColor: AppColors.fond,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.fond,
          foregroundColor: AppColors.texte,
          elevation: 0,
          centerTitle: true,
        ),
        // Style des gros boutons bleus (« Enregistrer le devoir », etc.)
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaire,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        // Style des champs de formulaire
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.carte,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primaire, width: 1.5),
          ),
        ),
      );
}
