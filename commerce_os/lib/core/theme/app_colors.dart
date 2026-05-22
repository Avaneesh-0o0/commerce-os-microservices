import 'package:flutter/material.dart';

class AppColors {
  // Deep dark backgrounds
  static const Color background = Color(0xFF09090B); // Vantablack/Dark Gray
  static const Color surface = Color(0xFF18181B);    // Slightly lighter card background
  static const Color surfaceHighlight = Color(0xFF27272A);
  static const Color surfaceLight = Color(0xFF27272A);
  static const Color glassHighlight = Color(0x1AFFFFFF);
  static const Color cardBackground = Color(0xFF18181B);

  // Neon accents
  static const Color electricCyan = Color(0xFF00E5FF);
  static const Color softPurple = Color(0xFFB388FF);
  static const Color neonPink = Color(0xFFFF4081);
  static const Color cyan = electricCyan;
  static const Color purple = softPurple;

  // Text
  static const Color textPrimary = Color(0xFFFAFAFA);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textTertiary = Color(0xFF71717A);
  static const Color textMuted = textSecondary;

  // Status
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Borders
  static const Color border = Color(0xFF27272A);
  static const Color borderGlow = Color(0x3300E5FF); // Faint cyan glow

  // Gradients
  static const Gradient primaryGradient = LinearGradient(
    colors: [electricCyan, softPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient cardGradient = LinearGradient(
    colors: [Color(0xFF18181B), Color(0xFF27272A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
