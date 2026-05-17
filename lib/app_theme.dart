import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF080818);
  static const surface = Color(0xFF12122A);
  static const card = Color(0xFF1A1A35);
  static const border = Color(0xFF2A2A50);
  static const glowBorder = Color(0xFF3D3D80);

  static const purple = Color(0xFF7C3AED);
  static const purpleLight = Color(0xFFA855F7);
  static const cyan = Color(0xFF06B6D4);
  static const gold = Color(0xFFF59E0B);
  static const green = Color(0xFF10B981);
  static const red = Color(0xFFEF4444);

  static const textPrimary = Color(0xFFEEEEFF);
  static const textSecondary = Color(0xFF9090B0);
  static const textMuted = Color(0xFF5A5A7A);

  // Legacy aliases so unchanged files still compile
  static const ink = Color(0xFF080818);
  static const ink2 = Color(0xFF9090B0);
  static const paper = Color(0xFF12122A);
  static const paper2 = Color(0xFF1A1A35);
  static const paper3 = Color(0xFF2A2A50);
  static const accent = Color(0xFF7C3AED);
  static const accent2 = Color(0xFFA855F7);
  static const highlight = Color(0xFF1E1A40);
  static const greenLight = Color(0xFF0D2B1F);
  static const redLight = Color(0xFF2B0D0D);
}

class AppGradients {
  static const primary = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gold = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const background = LinearGradient(
    colors: [Color(0xFF080818), Color(0xFF12122A), Color(0xFF080820)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const card = LinearGradient(
    colors: [Color(0xFF1E1E3A), Color(0xFF15152A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTextStyles {
  static const heading = TextStyle(
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    fontSize: 20,
    letterSpacing: -0.5,
  );

  static const body = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
    height: 1.7,
  );

  static const mono = TextStyle(
    fontFamily: 'Courier',
    color: AppColors.textMuted,
    fontSize: 11,
  );

  static const label = TextStyle(
    fontFamily: 'Courier',
    color: AppColors.textMuted,
    fontSize: 10,
    letterSpacing: 1.5,
    fontWeight: FontWeight.w600,
  );
}
