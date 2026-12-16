import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/product_cubit.dart';
import '../../logic/cubit/product_state.dart';
import '../../data/product_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/product_card.dart';
import '../../utils/formatters.dart';
import '../../widgets/state_views.dart';

/// One implementation for the five category screens.
///
/// The five original files were near-identical copies that drifted apart; each
/// one now passes its label, API category key and banner image here, so the
/// behaviour (category filter, in-screen search, count pill, empty and error
/// states) is defined once and stays identical across all five.
class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({
    super.key,
    required this.title,
    required this.category,
    required this.tagline,
    required this.searchHint,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final String title;

  /// Value matched against `product.category` (case-insensitive).
  final String category;
  final String tagline;
  final String searchHint;
  final String emptyTitle;
  final String emptyMessage;

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildBanner(context),
              if (_isSearching) _buildSearchField(context),
              const SizedBox(height: AppSpacing.md),
              _buildCountRow(context),
              const SizedBox(height: AppSpacing.xs),
              _buildGrid(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (int index) {
          if (index == 0) Navigator.pop(context);
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) Navigator.pushNamed(context, '/orders');
          if (index == 4) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }

  Widget _buildBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        0,
      ),
      height: 168,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brXl,
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          BlocBuilder<ProductCubit, ProductState>(
            builder: (BuildContext context, ProductState state) {
              final String banner = state is ProductSuccess
                  ? _bannerSource(state.products)
                  : '';
              if (banner.isEmpty) {
                return const DecoratedBox(
                  decoration: BoxDecoration(gradient: AppColors.heroGradient),
                );
              }
              return Image.network(
                banner,
                fit: BoxFit.cover,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) => const DecoratedBox(
                      decoration: BoxDecoration(gradient: AppColors.heroGradient),
                    ),
              );
            },
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0x660F172A), Color(0xF20F172A)],
                stops: <double>[0.0, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _GlassButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    _GlassButton(
                      icon: _isSearching
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      onTap: () {
                        setState(() {
                          _isSearching = !_isSearching;
                          if (!_isSearching) {
                            _searchController.clear();
                            _searchQuery = '';
                          }
                        });
                      },
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _GlassButton(
                      icon: Icons.shopping_cart_outlined,
                      onTap: () => Navigator.pushNamed(context, '/cart'),
                    ),
                  ],
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    0,
                    AppSpacing.xs,
                    AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.title.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.tagline,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        onChanged: (String value) =>
            setState(() => _searchQuery = value.trim()),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: widget.searchHint,
          fillColor: AppColors.surface,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.accent,
            size: 20,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCountRow(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        final int count = state is ProductSuccess
            ? _filter(state.products).length
            : 0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${widget.title} in stock',
                style: context.type.headlineSmall?.copyWith(fontSize: 16),
              ),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Text(
                    '$count ${count == 1 ? 'item' : 'items'}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accentDeep,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Banner photograph: the first catalogue photo of this category, so the
  /// banner is always one of the owner's own product images and never a
  /// bundled stock photo. Falls back to the brand gradient when the category
  /// has no products with a photo.
  String _bannerSource(List<ProductModel> products) {
    for (final ProductModel product in _filter(products)) {
      final String image = product.image ?? '';
      if (image.startsWith('http')) return image;
    }
    return '';
  }

  List<ProductModel> _filter(List<ProductModel> products) {
    return products.where((ProductModel product) {
      final String category =
          product.category?.toString().toLowerCase().trim() ?? '';
      if (category != widget.category.toLowerCase()) return false;

      if (_searchQuery.isEmpty) return true;
      final String title = product.title?.toString().toLowerCase() ?? '';
      return title.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Widget _buildGrid(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        if (state is ProductLoading) {
          return const AppSkeletonGrid(itemCount: 4, aspectRatio: 0.62);
        }

        if (state is ProductError) {
          return AppStateView(
            icon: Icons.error_outline_rounded,
            title: 'Unable to load ${widget.title.toLowerCase()}',
            message: friendlyError(state.message),
            tone: AppStateTone.danger,
            actionLabel: 'Try again',
            onAction: () => context.read<ProductCubit>().getProducts(),
          );
        }

        if (state is ProductSuccess) {
          final List<ProductModel> items = _filter(state.products);

          if (items.isEmpty) {
            return AppStateView(
              icon: _searchQuery.isEmpty
                  ? Icons.eco_outlined
                  : Icons.search_off_rounded,
              title: _searchQuery.isEmpty
                  ? widget.emptyTitle
                  : 'No match for "$_searchQuery"',
              message: _searchQuery.isEmpty
                  ? widget.emptyMessage
                  : 'Try a shorter word, or clear the search.',
              tone: _searchQuery.isEmpty
                  ? AppStateTone.neutral
                  : AppStateTone.accent,
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.62,
            ),
            itemBuilder: (BuildContext context, int index) {
              return ProductCard(product: items[index]);
            },
          );
        }

        return AppStateView(
          icon: Icons.eco_outlined,
          title: widget.emptyTitle,
          message: widget.emptyMessage,
          tone: AppStateTone.neutral,
        );
      },
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 19, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
