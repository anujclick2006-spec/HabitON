import 'package:flutter/material.dart';

/// Core visual design tokens for HabitON ("Playful Modern Minimalism").
abstract final class AppColors {
  // Brand & Vibrant Accents
  static const Color primary = Color(0xFF7C3AED); // Electric Purple
  static const Color primaryLight = Color(0xFF9F67FF);
  static const Color primaryDark = Color(0xFF5B21B6);

  static const Color accent = Color(0xFFC7F36B); // Neon Lime
  static const Color accentDark = Color(0xFF9ED43B);

  static const Color secondary = Color(0xFFFF6B6B); // Coral / Orange-Red
  static const Color amber = Color(0xFFFBBF24);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color pink = Color(0xFFF472B6);

  // Default Dark Theme Surfaces
  static const Color background = Color(0xFF111827);
  static const Color surface = Color(0xFF1F2937);
  static const Color surfaceElevated = Color(0xFF273244);
  static const Color border = Color(0xFF374151);

  // Midnight OLED Surfaces
  static const Color midnightBackground = Color(0xFF070B14);
  static const Color midnightSurface = Color(0xFF111827);
  static const Color midnightSurfaceElevated = Color(0xFF1A2234);

  // Accessible Light Surfaces
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark Mode Typography & Status
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);

  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFFF6B6B);

  /// Curated vibrant swatch palette for user habit customization.
  static const List<Color> habitPalette = <Color>[
    primary,
    accent,
    secondary,
    cyan,
    amber,
    pink,
    success,
    Color(0xFF60A5FA),
  ];
}
