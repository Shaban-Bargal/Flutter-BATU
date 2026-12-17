import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color accent = Color(0xFF0F766E);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  static const Color accentDeep = Color(0xFF115E59);
  static const Color accentDeeper = Color(0xFF134E4A);
  static const Color accentBright = Color(0xFF14B8A6);
  static const Color accentMist = Color(0xFFCCFBF1);
  static const Color accentSoft = Color(0xFFE6F4F1);

  static const Color ocean = Color(0xFF0E7490);
  static const Color oceanSoft = Color(0xFFE0F2FE);

  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color surfaceSunken = Color(0xFFE9EFF5);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color outline = Color(0xFFCBD5E1);
  static const Color outlineSoft = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color heart = Color(0xFFE11D48);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[accent, accentDeep, Color(0xFF0B3B38)],
    stops: <double>[0.0, 0.55, 1.0],
  );

  static const LinearGradient mistGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[accentSoft, background],
  );

  static const LinearGradient photoGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFF8FAFC), Color(0xFFEAF4F2)],
  );

  static const LinearGradient scrimGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0x000F172A), Color(0xE60F172A)],
    stops: <double>[0.35, 1.0],
  );

  static Color shadow([double alpha = 0.08]) =>
      const Color(0xFF0F172A).withValues(alpha: alpha);

  static Color alpha(Color color, double opacity) =>
      color.withValues(alpha: opacity.clamp(0.0, 1.0));
}
