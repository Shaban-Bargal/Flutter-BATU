import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'product_image.dart';

/// Circular category tile: photo in a white ring, label underneath.
///
/// The constructor is unchanged from the original widget
/// (`image`, `title`, `targetScreen`) so any screen that already used it keeps
/// working; only the presentation changed.
class CategoryItem extends StatelessWidget {
  const CategoryItem({
    super.key,
    required this.image,
    required this.title,
    required this.targetScreen,
    this.size = 68,
  });

  final String image;
  final String title;
  final Widget targetScreen;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        borderRadius: AppRadius.brLg,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (BuildContext context) => targetScreen),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxs,
            vertical: AppSpacing.xxs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: size,
                height: size,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.outlineSoft),
                  boxShadow: AppShadows.card,
                ),
                child: ClipOval(
                  child: ProductImage(
                    source: image,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                width: size + 30,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.labelMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
