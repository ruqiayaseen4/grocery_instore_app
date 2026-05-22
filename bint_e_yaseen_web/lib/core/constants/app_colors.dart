import 'package:flutter/material.dart';

class AppColors {
  const AppColors();

  // ── Main Theme ──────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF7b2fbe);
  static const Color primaryDark = Color(0xFF3A1F4A);
  static const Color primaryLight = Color(0xFF9b30d9);

  static const Color accent = Color(0xFFF5C033);
  static const Color accentDark = Color(0xFFD4A017);

  // Background (Glassmorphism Dark)
  static const Color backgroundStart = Color(0xFF1a0530);
  static const Color backgroundEnd = Color(0xFF2a0845);

  // Glass Effect
  static const Color glassBackground = Colors.white;
  static const Color glassBorder = Color(0xFF9b30d9);

  // Text
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9b30d9);
  static const Color textHint = Colors.white60;

  // Status Colors
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF1976D2);

  // Stock Status
  static const Color lowStock = Color(0xFFFF9800);
  static const Color criticalStock = Color(0xFFF44336);
  static const Color goodStock = Color(0xFF4CAF50);

  // Button & Card
  static const Color buttonPrimary = Color(0xFF7b2fbe);
}

extension AppColorsGradient on AppColors {
  static LinearGradient get backgroundGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.backgroundStart,
      AppColors.backgroundEnd,
    ],
  );

  static LinearGradient get primaryGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primary,
      AppColors.primaryLight,
    ],
  );

  static LinearGradient get accentGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.accent,
      AppColors.accentDark,
    ],
  );
}