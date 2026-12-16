import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Layout rhythm. One scale for gaps, one for corner radii, one for elevation.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 44;

  /// Standard page gutter. Wide enough to feel generous on a 390pt phone.
  static const EdgeInsets page = EdgeInsets.fromLTRB(lg, sm, lg, xl);

  /// Page gutter for scroll views that sit under a floating bottom bar.
  static const EdgeInsets pageWithNav = EdgeInsets.fromLTRB(lg, sm, lg, 120);
}

abstract final class AppRadius {
  static const double xs = 10;
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 22;
  static const double xl = 28;
  static const double xxl = 34;
  static const double pill = 999;

  static const BorderRadius brXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius brSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius brMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius brLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius brXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius brXxl = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius brPill = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppShadows {
  /// Resting card. Barely there, just enough to lift the white off the tint.
  static List<BoxShadow> get card => <BoxShadow>[
    BoxShadow(
      color: AppColors.shadow(0.05),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: AppColors.shadow(0.03),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  /// Hovered / emphasised card.
  static List<BoxShadow> get lifted => <BoxShadow>[
    BoxShadow(
      color: AppColors.shadow(0.10),
      blurRadius: 32,
      offset: const Offset(0, 16),
    ),
  ];

  /// Teal glow under primary actions and the hero panel.
  static List<BoxShadow> get accentGlow => <BoxShadow>[
    BoxShadow(
      color: AppColors.accent.withValues(alpha: 0.28),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];

  /// Floating bottom bar.
  static List<BoxShadow> get bar => <BoxShadow>[
    BoxShadow(
      color: AppColors.shadow(0.08),
      blurRadius: 24,
      offset: const Offset(0, -6),
    ),
  ];
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 340);
  static const Duration entrance = Duration(milliseconds: 520);

  static const Curve curve = Curves.easeOutCubic;
  static const Curve emphasised = Curves.easeOutBack;
}
