import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../logic/cubit/cart_cubit.dart';
import '../logic/cubit/favorite_cubit.dart';
import '../data/product_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'add_to_cart_button.dart';
import 'app_feedback.dart';
import 'product_image.dart';

/// Image-forward product tile used by home, all products, the category screens
/// and the "more from this category" grid.
///
/// Same contract as before: it reads [FavoriteCubit] and [CartCubit] itself, so
/// any grid can drop it in without wiring anything up.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoriteCubit, FavoriteState>(
      builder: (BuildContext context, FavoriteState favState) {
        return BlocBuilder<CartCubit, CartState>(
          builder: (BuildContext context, CartState cartState) {
            final bool isFav = context.read<FavoriteCubit>().isFavorite(
              product,
            );
            final bool isInCart = context.read<CartCubit>().cartItems.any(
              (ProductModel item) => item.id == product.id,
            );

            return DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.brLg,
                border: Border.all(color: AppColors.outlineSoft),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: Stack(
                      children: <Widget>[
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.xs,
                              AppSpacing.xs,
                              AppSpacing.xs,
                              0,
                            ),
                            child: ProductImage(source: product.image ?? ''),
                          ),
                        ),
                        Positioned(
                          top: AppSpacing.xs + 2,
                          right: AppSpacing.xs + 2,
                          child: _FavouriteHeart(
                            isFavourite: isFav,
                            onTap: () {
                              context.read<FavoriteCubit>().toggleFavorite(
                                product,
                              );
                              showAppSnack(
                                context,
                                isFav
                                    ? 'Removed from favourites'
                                    : 'Saved to favourites',
                                tone: isFav
                                    ? AppSnackTone.neutral
                                    : AppSnackTone.success,
                              );
                            },
                          ),
                        ),
                        if (isInCart)
                          Positioned(
                            top: AppSpacing.xs + 2,
                            left: AppSpacing.xs + 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface.withValues(
                                  alpha: 0.94,
                                ),
                                borderRadius: AppRadius.brPill,
                                border: Border.all(
                                  color: AppColors.accentMist,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 11,
                                    color: AppColors.accent,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'In basket',
                                    style: context.type.labelSmall?.copyWith(
                                      fontSize: 9.5,
                                      letterSpacing: 0.2,
                                      color: AppColors.accentDeep,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          (product.category ?? 'Fresh').toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 9,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product.title ?? 'No Name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    money(product.effectivePrice),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.type.titleLarge?.copyWith(
                                      fontSize: 15,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  if (product.hasOffer)
                                    Text(
                                      money(product.price),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.type.bodySmall?.copyWith(
                                        fontSize: 11,
                                        color: AppColors.textTertiary,
                                        decoration:
                                            TextDecoration.lineThrough,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            AddToCartButton(
                              compact: true,
                              inCart: isInCart,
                              onPressed: () {
                                context.read<CartCubit>().addToCart(product);
                                showAppSnack(
                                  context,
                                  '${product.title ?? 'Item'} added',
                                  tone: AppSnackTone.success,
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Heart with a springy press: the icon pops and the colour swaps.
class _FavouriteHeart extends StatefulWidget {
  const _FavouriteHeart({required this.isFavourite, required this.onTap});

  final bool isFavourite;
  final VoidCallback onTap;

  @override
  State<_FavouriteHeart> createState() => _FavouriteHeartState();
}

class _FavouriteHeartState extends State<_FavouriteHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppSemanticColors semantic = context.semantic;
    return GestureDetector(
      onTap: () {
        _controller.forward(from: 0);
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double t = _controller.value;
          final double scale = 1 + 0.18 * (t < 0.5 ? t * 2 : (1 - t) * 2);
          return Transform.scale(scale: scale, child: child);
        },
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.94),
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.shadow(0.12),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            widget.isFavourite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 16,
            color: widget.isFavourite
                ? semantic.heart
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
