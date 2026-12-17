import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/product_cubit.dart';
import '../../logic/cubit/product_state.dart';
import '../../data/product_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/state_views.dart';

import '../../data/store_categories.dart';
import '../categories/category_screens.dart';

class AllProduct extends StatelessWidget {
  const AllProduct({super.key});

  static const Map<String, IconData> categoryIcons = {
    "Instant": Icons.ramen_dining_rounded,
    "Dairy": Icons.egg_alt_rounded,
    "Drinks": Icons.local_drink_rounded,
    "Grains": Icons.grass_rounded,
    "Bakery": Icons.bakery_dining_rounded,
    "Fruits": Icons.apple_rounded,
    "Vegetables": Icons.eco_rounded,
  };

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
          'All categories',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        centerTitle: false,
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (BuildContext context, ProductState state) {
          if (state is ProductSuccess) {
            final List<StoreCategory> categories = <StoreCategory>[
              for (final StoreCategory category in storeCategories)
                if (state.products.any(
                  (ProductModel product) => product.category == category.path,
                ))
                  category,
            ];
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              physics: const BouncingScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: 0.94,
              ),
              itemBuilder: (BuildContext context, int index) {
                final StoreCategory category = categories[index];
                final List<ProductModel> items = state.products
                    .where((ProductModel p) => p.category == category.path)
                    .toList();

                return _CategoryTile(
                  name: category.label,
                  count: items.length,
                  image: items.isEmpty ? '' : (items.first.image ?? ''),
                  icon: categoryIcons[category.path] ?? Icons.category_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => categoryScreen(category, items),
                      ),
                    );
                  },
                );
              },
            );
          }

          if (state is ProductError) {
            return AppStateView(
              icon: Icons.wifi_off_rounded,
              title: 'Categories unavailable',
              message: friendlyError(state.message),
              tone: AppStateTone.danger,
              actionLabel: 'Try again',
              onAction: () => context.read<ProductCubit>().getProducts(),
            );
          }

          return const AppSkeletonGrid(
            itemCount: 4,
            aspectRatio: 0.94,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (int index) {
          if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
          }
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) Navigator.pushNamed(context, '/orders');
          if (index == 4) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({
    required this.name,
    required this.count,
    required this.image,
    required this.icon,
    required this.onTap,
  });

  final String name;
  final int count;
  final String image;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: AppDurations.fast,
        curve: AppDurations.curve,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brLg,
            boxShadow: AppShadows.card,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (widget.image.isNotEmpty)
                Image.network(
                  widget.image,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) => _gradientFallback(),
                )
              else
                _gradientFallback(),
              const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.scrimGradient),
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.count} ${widget.count == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: AppColors.accentDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradientFallback() {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Center(
        child: Icon(
          widget.icon,
          size: 46,
          color: Colors.white.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
