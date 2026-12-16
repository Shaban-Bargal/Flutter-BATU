import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/product_model.dart';
import '../../logic/cubit/cart_cubit.dart';
import '../../logic/cubit/favorite_cubit.dart';
import '../../logic/cubit/product_cubit.dart';
import '../../logic/cubit/product_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_image.dart';

/// Full page for one product. The catalogue already carries every field the
/// backend returns for it, so the page renders that product directly and lists
/// the rest of its category underneath from the same catalogue.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final ProductModel product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  ProductModel get _product => widget.product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildPhoto(context),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      (_product.category ?? 'Grocery').toUpperCase(),
                      style: context.type.labelSmall?.copyWith(
                        color: AppColors.accentDeep,
                        fontSize: 9.5,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _product.title ?? 'No Name',
                      style: context.type.displaySmall?.copyWith(
                        fontSize: 26,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          money(_product.displayPrice),
                          style: context.type.displayMedium?.copyWith(
                            fontSize: 30,
                            color: AppColors.accentDeep,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            'per pack',
                            style: context.type.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_product.descriptionLines.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'About this product',
                        style: context.type.headlineSmall?.copyWith(
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      for (final String line in _product.descriptionLines)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.only(top: 5, right: 8),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  size: 13,
                                  color: AppColors.accent,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  line,
                                  style: context.type.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.45,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _buildQuantityCard(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildMoreFromCategory(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBasketBar(context),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        0,
      ),
      child: Stack(
        children: <Widget>[
          Container(
            height: 300,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.brXl,
              border: Border.all(color: AppColors.outlineSoft),
              boxShadow: AppShadows.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ProductImage(
                source: _product.image ?? '',
                fit: BoxFit.contain,
                borderRadius: AppRadius.brLg,
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.sm,
            child: _RoundButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm,
            child: BlocBuilder<FavoriteCubit, FavoriteState>(
              builder: (BuildContext context, FavoriteState state) {
                final bool isFav = context.read<FavoriteCubit>().isFavorite(
                  _product,
                );
                return _RoundButton(
                  icon: isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: isFav ? AppColors.heart : AppColors.textPrimary,
                  onTap: () {
                    context.read<FavoriteCubit>().toggleFavorite(_product);
                    showAppSnack(
                      context,
                      isFav ? 'Removed from saved' : 'Saved for later',
                      tone: isFav
                          ? AppSnackTone.neutral
                          : AppSnackTone.success,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outlineSoft),
      ),
      child: Row(
        children: <Widget>[
          Text(
            'Quantity',
            style: context.type.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          _StepperButton(
            icon: Icons.remove_rounded,
            enabled: _quantity > 1,
            onTap: () => setState(() => _quantity--),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$_quantity',
              textAlign: TextAlign.center,
              style: context.type.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add_rounded,
            enabled: true,
            filled: true,
            onTap: () => setState(() => _quantity++),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreFromCategory(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        if (state is! ProductSuccess) return const SizedBox.shrink();

        final List<ProductModel> others = state.products
            .where(
              (ProductModel product) =>
                  product.category == _product.category &&
                  product.id != _product.id,
            )
            .take(6)
            .toList();

        if (others.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'More from ${_product.category}',
              style: context.type.headlineSmall?.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: others.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  return SizedBox(
                    width: 170,
                    child: ProductCard(product: others[index]),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBasketBar(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (BuildContext context, CartState state) {
        return Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(
              top: BorderSide(color: AppColors.outlineSoft),
            ),
            boxShadow: AppShadows.bar,
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Total',
                      style: context.type.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    Text(
                      money(_product.displayPrice * _quantity),
                      style: context.type.headlineSmall?.copyWith(
                        fontSize: 18,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      final CartCubit cart = context.read<CartCubit>();
                      for (int i = 0; i < _quantity; i++) {
                        cart.addToCart(_product);
                      }
                      showAppSnack(
                        context,
                        '$_quantity x ${_product.title} added to basket',
                        tone: AppSnackTone.success,
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.brSm,
                      ),
                    ),
                    icon: const Icon(
                      Icons.shopping_bag_rounded,
                      size: 18,
                    ),
                    label: const Text('Add to basket'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textPrimary,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 19, color: iconColor),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.accent : AppColors.surfaceMuted,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 18,
            color: filled
                ? Colors.white
                : (enabled ? AppColors.textPrimary : AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}
