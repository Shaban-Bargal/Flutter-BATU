import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Tone of a status view. Keeps the empty / error / info variants visually
/// related instead of each screen inventing its own.
enum AppStateTone { neutral, accent, danger }

/// The card used for empty results, failed loads and "nothing here yet".
///
/// Replaces the old mix of raw `Text(...)` and one-off glass containers so the
/// app never shows an unstyled error string.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.tone = AppStateTone.accent,
    this.dense = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppStateTone tone;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final AppSemanticColors semantic = context.semantic;
    final Color accent = switch (tone) {
      AppStateTone.danger => semantic.danger,
      AppStateTone.neutral => AppColors.textSecondary,
      AppStateTone.accent => AppColors.accent,
    };
    final Color wash = switch (tone) {
      AppStateTone.danger => semantic.dangerContainer,
      AppStateTone.neutral => AppColors.surfaceMuted,
      AppStateTone.accent => AppColors.accentSoft,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(dense ? AppSpacing.lg : AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.brXl,
            border: Border.all(color: AppColors.outlineSoft),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: dense ? 60 : 74,
                height: dense ? 60 : 74,
                decoration: BoxDecoration(color: wash, shape: BoxShape.circle),
                child: Icon(icon, size: dense ? 28 : 34, color: accent),
              ),
              SizedBox(height: dense ? AppSpacing.md : AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.type.headlineSmall,
              ),
              if (message != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: context.type.bodyMedium,
                ),
              ],
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pulsing placeholder grid shown while products load, so the first paint is
/// never an empty screen with a spinner in the middle of it.
class AppSkeletonGrid extends StatefulWidget {
  const AppSkeletonGrid({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.aspectRatio = 0.62,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xs,
      AppSpacing.lg,
      AppSpacing.xl,
    ),
    this.shrinkWrap = true,
  });

  final int itemCount;
  final int crossAxisCount;
  final double aspectRatio;
  final EdgeInsets padding;
  final bool shrinkWrap;

  @override
  State<AppSkeletonGrid> createState() => _AppSkeletonGridState();
}

class _AppSkeletonGridState extends State<AppSkeletonGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double glow =
            0.42 + 0.4 * Curves.easeInOut.transform(_controller.value);
        return GridView.builder(
          shrinkWrap: widget.shrinkWrap,
          physics: const NeverScrollableScrollPhysics(),
          padding: widget.padding,
          itemCount: widget.itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.crossAxisCount,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: widget.aspectRatio,
          ),
          itemBuilder: (BuildContext context, int index) =>
              _SkeletonCard(glow: glow),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.glow});

  final double glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outlineSoft),
      ),
      padding: const EdgeInsets.all(AppSpacing.xs + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted.withValues(alpha: glow),
                borderRadius: AppRadius.brMd,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: 9,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted.withValues(alpha: glow),
              borderRadius: AppRadius.brPill,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            height: 9,
            width: 64,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted.withValues(alpha: glow),
              borderRadius: AppRadius.brPill,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
