import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Product photography with one rule: the photograph is whatever the product
/// database returned for this item. Nothing is bundled, seeded or borrowed from
/// outside, so a source that is not a network URL is shown as "no photo" rather
/// than as a stock image.
///
/// Handles the three states that matter: fade-in on first frame, a soft
/// placeholder while loading, and a calm fallback when the image fails.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.brMd,
  });

  final String source;
  final BoxFit fit;
  final BorderRadius borderRadius;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (source.trim().isEmpty || !_isNetwork) return _fallback();

    final Widget image = Image.network(
      source,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      frameBuilder:
          (
            BuildContext context,
            Widget child,
            int? frame,
            bool wasSynchronouslyLoaded,
          ) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: AppDurations.slow,
              curve: AppDurations.curve,
              child: child,
            );
          },
      loadingBuilder:
          (
            BuildContext context,
            Widget child,
            ImageChunkEvent? progress,
          ) {
            if (progress == null) return child;
            return _placeholder();
          },
      errorBuilder:
          (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
          ) => _fallback(),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.expand(child: image),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.photoGradient),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.photoGradient),
      alignment: Alignment.center,
      child: Icon(
        Icons.shopping_basket_outlined,
        size: 26,
        color: AppColors.accent.withValues(alpha: 0.35),
      ),
    );
  }
}
