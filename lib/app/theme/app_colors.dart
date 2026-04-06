import 'package:flutter/material.dart';

abstract class AppColors {
  // --- Primary ---
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF3730A3);

  // --- Surface ---
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // --- Text ---
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFFCBD5E1);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // --- Semantic ---
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // --- Border ---
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderFocus = Color(0xFF4F46E5);

  // --- Calendar specific ---
  static const Color calendarGrid = Color(0xFFE2E8F0);
  static const Color currentTimeIndicator = Color(0xFFEF4444);
  static const Color unavailableBlock = Color(0xFFF1F5F9);
  static const Color dragPreview = Color(0x804F46E5); // 50% opacity primary

  // --- Category defaults ---
  static const Color categoryWork = Color(0xFF4F46E5);
  static const Color categoryStudy = Color(0xFF0891B2);
  static const Color categoryExercise = Color(0xFF16A34A);
  static const Color categoryLife = Color(0xFFCA8A04);
  static const Color categorySocial = Color(0xFFDB2777);
  static const Color categoryRest = Color(0xFF9CA3AF);
}
