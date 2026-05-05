import 'package:flutter/material.dart';

class AppColors {
  // Primary teal (from logo)
  static const Color primary = Color(0xFF1AAFA6);
  static const Color primaryLight = Color(0xFF4ECDC4);
  static const Color primaryDark = Color(0xFF0D8F87);

  // Accent pink (from logo)
  static const Color accent = Color(0xFFE91E8C);
  static const Color accentLight = Color(0xFFF06DB3);
  static const Color accentDark = Color(0xFFBF0070);

  // Neutral
  static const Color background = Color(0xFFF5FAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEFF7F7);
  static const Color border = Color(0xFFD4ECEB);

  // Text
  static const Color textPrimary = Color(0xFF0D2B2A);
  static const Color textSecondary = Color(0xFF4A6B6A);
  static const Color textHint = Color(0xFF8AADAC);

  // Status
  static const Color pending = Color(0xFFF59E0B);
  static const Color pendingBg = Color(0xFFFEF3C7);
  static const Color reviewing = Color(0xFF3B82F6);
  static const Color reviewingBg = Color(0xFFDDEAFE);
  static const Color matched = Color(0xFF10B981);
  static const Color matchedBg = Color(0xFFD1FAE5);
  static const Color rejected = Color(0xFFEF4444);
  static const Color rejectedBg = Color(0xFFFEE2E2);

  // Chart colors
  static const List<Color> chartColors = [
    primary, accent, Color(0xFF8B5CF6), Color(0xFFF59E0B), Color(0xFF10B981),
  ];

  // Shadows
  static const Color shadowColor = Color(0x1A1AAFA6);
}
