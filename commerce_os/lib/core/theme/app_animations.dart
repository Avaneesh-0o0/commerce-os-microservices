/// CommerceOS Design System — Animation Constants
///
/// Motion Design Rules:
/// - All animations use eased curves (NO linear).
/// - Durations stay between 200ms–700ms.
/// - Buttons use micro-scale feedback (0.95).
/// - Avoid excessive bounce.
/// - Real-time updates animate softly (cross-fade/scale).
import 'package:flutter/animation.dart';

class AppAnimations {
  AppAnimations._();

  // ── Durations ──
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration splash = Duration(milliseconds: 700);
  static const Duration pageTransition = Duration(milliseconds: 400);

  // ── Curves ──
  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve entranceCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve bounceCurve = Curves.easeOutBack;
  static const Curve sharpCurve = Curves.easeOutQuart;

  // ── Micro-interaction scales ──
  static const double buttonTapScale = 0.95;
  static const double cardTapScale = 0.97;

  // ── Stagger delays for list items ──
  static const Duration staggerDelay = Duration(milliseconds: 50);
}
