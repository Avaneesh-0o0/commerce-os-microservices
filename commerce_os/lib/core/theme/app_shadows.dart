/// CommerceOS Design System — Shadow Presets
///
/// Consistent shadow softness across all components.
/// No harsh dropshadows allowed.
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get soft => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get medium => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get glow => [
        BoxShadow(
          color: AppColors.cyan.withValues(alpha: 0.15),
          blurRadius: 20,
          spreadRadius: 2,
        ),
      ];

  static List<BoxShadow> glowColor(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.15),
          blurRadius: 20,
          spreadRadius: 2,
        ),
      ];
}
