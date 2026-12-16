import 'package:flutter/material.dart';

/// Palette "D — Ocean".
///
/// The five colours below are the brand anchors. Everything else in this file
/// is derived from them so no screen has to invent a colour of its own.
///
///   accent / primary  #0F766E  deep teal
///   app background    #F8FAFC  pale slate
///   cards / surfaces  #FFFFFF  white
///   primary text      #0F172A  ink navy
///   secondary text    #64748B  slate grey
abstract final class AppColors {
  // ---- Brand anchors -------------------------------------------------------
  static const Color accent = Color(0xFF0F766E);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  // ---- Derived teal ramp ---------------------------------------------------
  static const Color accentDeep = Color(0xFF115E59);
  static const Color accentDeeper = Color(0xFF134E4A);
  static const Color accentBright = Color(0xFF14B8A6);
  static const Color accentMist = Color(0xFFCCFBF1);
  static const Color accentSoft = Color(0xFFE6F4F1);

  // ---- Derived ocean blue (tertiary, used sparingly) -----------------------
  static const Color ocean = Color(0xFF0E7490);
  static const Color oceanSoft = Color(0xFFE0F2FE);

  // ---- Neutrals ------------------------------------------------------------
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color surfaceSunken = Color(0xFFE9EFF5);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color outline = Color(0xFFCBD5E1);
  static const Color outlineSoft = Color(0xFFE2E8F0);

  // ---- Status --------------------------------------------------------------
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color heart = Color(0xFFE11D48);

  // ---- Gradients -----------------------------------------------------------
  /// Deep-sea gradient used for hero panels, the login shell and the profile
  /// header. Photographs well and stays readable under white type.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[accent, accentDeep, Color(0xFF0B3B38)],
    stops: <double>[0.0, 0.55, 1.0],
  );

  /// Lighter teal wash for large surfaces that must not overpower content.
  static const LinearGradient mistGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[accentSoft, background],
  );

  /// Tint behind product photography.
  static const LinearGradient photoGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFF8FAFC), Color(0xFFEAF4F2)],
  );

  /// Scrim for text laid over category imagery.
  static const LinearGradient scrimGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0x000F172A), Color(0xE60F172A)],
    stops: <double>[0.35, 1.0],
  );

  /// Colour used for drop shadows. Ink navy keeps shadows cool, never muddy.
  static Color shadow([double alpha = 0.08]) =>
      const Color(0xFF0F172A).withValues(alpha: alpha);

  /// Convenience so screens never call `withValues` with a raw literal.
  static Color alpha(Color color, double opacity) =>
      color.withValues(alpha: opacity.clamp(0.0, 1.0));
}
