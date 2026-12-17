import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

enum AppSnackTone { neutral, success, error, info }

void showAppSnack(
  BuildContext context,
  String message, {
  AppSnackTone tone = AppSnackTone.neutral,
  Duration duration = const Duration(milliseconds: 1500),
}) {
  final AppSemanticColors semantic = context.semantic;
  final (IconData icon, Color color) = switch (tone) {
    AppSnackTone.success => (Icons.check_circle_rounded, AppColors.accentMist),
    AppSnackTone.error => (Icons.error_rounded, const Color(0xFFFCA5A5)),
    AppSnackTone.info => (Icons.info_rounded, AppColors.oceanSoft),
    AppSnackTone.neutral => (Icons.bolt_rounded, AppColors.accentMist),
  };
  final Color background = tone == AppSnackTone.error
      ? semantic.danger
      : AppColors.textPrimary;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: background,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        margin: const EdgeInsets.all(AppSpacing.md),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
        content: Row(
          children: <Widget>[
            Icon(icon, color: color, size: 19),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
