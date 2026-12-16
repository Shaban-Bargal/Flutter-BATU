import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/cart_cubit.dart';
import '../../logic/cubit/favorite_cubit.dart';
import '../../data/product_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/add_to_cart_button.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/product_image.dart';
import '../../widgets/state_views.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.outlineSoft),
            ),
          ),
        ),
        title: Text(
          'Saved',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        actions: <Widget>[
          BlocBuilder<FavoriteCubit, FavoriteState>(
            builder: (BuildContext context, FavoriteState state) {
              final int count = context
                  .read<FavoriteCubit>()
                  .favoriteProducts
                  .length;
              if (count == 0) return const SizedBox(width: AppSpacing.lg);
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: context.semantic.dangerContainer,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Text(
                      '$count ${count == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        color: context.semantic.heart,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<FavoriteCubit, FavoriteState>(
        builder: (BuildContext context, FavoriteState state) {
          final List<dynamic> favoriteProducts = context
              .read<FavoriteCubit>()
              .favoriteProducts;

          if (favoriteProducts.isEmpty) {
            return AppStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved yet',
              message: 'Tap the heart on any product to keep it here for later.',
              actionLabel: 'Explore products',
              onAction: () => Navigator.pushReplacementNamed(context, '/'),
            );
          }

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            itemCount: favoriteProducts.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final ProductModel item = favoriteProducts[index] as ProductModel;
              return _SavedTile(item: item);
            },
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTap: (int index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/');
          if (index == 1) return;
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) Navigator.pushNamed(context, '/orders');
          if (index == 4) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({required this.item});

  final ProductModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outlineSoft),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 76,
            height: 76,
            child: ProductImage(source: item.image ?? ''),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title ?? 'No Name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Text(
                    money(item.displayPrice),
                    style: const TextStyle(
                      color: AppColors.accentDeep,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AddToCartButton(
            iconOnly: true,
            onPressed: () {
              context.read<CartCubit>().addToCart(item);
              showAppSnack(
                context,
                '${item.title ?? 'Item'} added',
                tone: AppSnackTone.success,
              );
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: () {
              context.read<FavoriteCubit>().toggleFavorite(item);
              showAppSnack(
                context,
                'Removed from favourites',
                tone: AppSnackTone.neutral,
              );
            },
            tooltip: 'Remove from favourites',
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            style: IconButton.styleFrom(
              backgroundColor: context.semantic.dangerContainer,
              foregroundColor: context.semantic.danger,
            ),
          ),
        ],
      ),
    );
  }
}
