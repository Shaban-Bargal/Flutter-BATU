import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type scale.
///
/// Tight tracking on the big sizes and heavy weights on the small ones give the
/// app a confident, editorial feel without shipping a custom font. If a brand
/// font is added later, set `fontFamily` once in [AppTheme] and every style
/// below inherits it.
abstract final class AppTypography {
  static const TextTheme textTheme = TextTheme(
    // Hero numbers and screen-defining lines.
    displayLarge: TextStyle(
      fontSize: 34,
      height: 1.12,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.0,
      color: AppColors.textPrimary,
    ),
    displayMedium: TextStyle(
      fontSize: 28,
      height: 1.16,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: AppColors.textPrimary,
    ),
    displaySmall: TextStyle(
      fontSize: 24,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      color: AppColors.textPrimary,
    ),
    // Section and card headlines.
    headlineLarge: TextStyle(
      fontSize: 22,
      height: 1.24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontSize: 19,
      height: 1.28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: AppColors.textPrimary,
    ),
    headlineSmall: TextStyle(
      fontSize: 17,
      height: 1.3,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: AppColors.textPrimary,
    ),
    // Rows, tiles, list items.
    titleLarge: TextStyle(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 14.5,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    // Reading text.
    bodyLarge: TextStyle(
      fontSize: 15,
      height: 1.45,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    bodyMedium: TextStyle(
      fontSize: 13.5,
      height: 1.45,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 1.4,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    // Buttons, chips, pills.
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
      color: AppColors.textPrimary,
    ),
    labelMedium: TextStyle(
      fontSize: 12.5,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      color: AppColors.textPrimary,
    ),
    labelSmall: TextStyle(
      fontSize: 10.5,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.1,
      color: AppColors.textSecondary,
    ),
  );

  /// Small caps eyebrow used above headlines ("FRESH TODAY").
  static const TextStyle eyebrow = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    color: AppColors.accent,
  );

  /// Price numerals: tabular-feeling and heavy so totals line up.
  static const TextStyle price = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );
}
