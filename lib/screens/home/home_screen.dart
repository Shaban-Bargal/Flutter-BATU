import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/cart_cubit.dart';
import '../../logic/cubit/product_cubit.dart';
import '../../logic/cubit/product_state.dart';
import '../../data/product_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/category_item.dart';
import '../../widgets/product_card.dart';
import '../../utils/formatters.dart';
import '../../widgets/state_views.dart';

import '../categories/category_screens.dart';
import '../../data/store_categories.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedChip = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesSearch(dynamic product, String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return true;

    final title = (product.title ?? '').toString().toLowerCase().trim();
    final category = (product.category ?? '').toString().toLowerCase().trim();

    return title.contains(q) || category.contains(q);
  }

  String get _greeting {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: IgnorePointer(child: _AmbientWash()),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: AppSpacing.pageWithNav,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildHeader(context),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSearchField(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildFilterChips(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildHero(context),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionHeader(
                    title: 'Shop by category',
                    actionLabel: 'View all',
                    onAction: () => Navigator.pushNamed(context, '/allProducts'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildCategories(context),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionHeader(
                    title: 'Fresh picks',
                    actionLabel: 'See all',
                    onAction: () => Navigator.pushNamed(context, '/freshPicks'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildFreshPicks(context),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionHeader(
                    title: 'Popular today',
                    actionLabel: 'See all',
                    onAction: () => Navigator.pushNamed(context, '/allProducts'),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildProductsSection(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildAboutBanner(context),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        floating: true,
        onTap: (int index) {
          if (index == 0) return;
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: AppRadius.brSm,
            boxShadow: AppShadows.accentGlow,
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'FRESH TODAY',
                style: context.type.labelSmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 9.5,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.headlineMedium?.copyWith(
                  fontSize: 20,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        _buildCartButton(context),
        const SizedBox(width: AppSpacing.xs),
        IconButton(
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
          },
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout_rounded, size: 20),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.outlineSoft),
            padding: const EdgeInsets.all(AppSpacing.sm),
          ),
        ),
      ],
    );
  }

  Widget _buildCartButton(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (BuildContext context, CartState state) {
        final int count = context.read<CartCubit>().cartItems.length;
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            IconButton(
              onPressed: () => Navigator.pushNamed(context, '/cart'),
              tooltip: 'Basket',
              icon: const Icon(Icons.shopping_cart_outlined, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.outlineSoft),
                padding: const EdgeInsets.all(AppSpacing.sm),
              ),
            ),
            if (count > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 18),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: AppRadius.brPill,
                    border: Border.all(color: AppColors.surface, width: 1.6),
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.outlineSoft),
        boxShadow: AppShadows.card,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (String value) {
          setState(() {
            _searchQuery = value.trim();
            if (_searchQuery.isEmpty) {
              _selectedChip = 'All';
            }
          });
        },
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Search vegetables, fruits, bakery...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.accent,
            size: 21,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.textSecondary,
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _selectedChip = 'All';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  /// Filter chips mirror the web store: the same labels, in the same order,
  /// scoped to the categories the catalogue actually has. The chip filters on
  /// the API category value, so a label change never breaks the filter.
  Widget _buildFilterChips() {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        final List<StoreCategory> available = state is ProductSuccess
            ? <StoreCategory>[
                for (final StoreCategory category in storeCategories)
                  if (state.products.any(
                    (ProductModel product) =>
                        product.category == category.path,
                  ))
                    category,
              ]
            : const <StoreCategory>[];

        return SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: available.length + 1,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.xs),
            itemBuilder: (BuildContext context, int index) {
              final StoreCategory? category =
                  index == 0 ? null : available[index - 1];
              final String label = category?.label ?? 'All';
              final String path = category?.path ?? 'All';
              return _FilterChip(
                label: label,
                selected: _selectedChip == path,
                onTap: () {
                  setState(() {
                    _selectedChip = path;
                    _searchQuery = '';
                    _searchController.clear();
                  });
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.brXl,
        boxShadow: AppShadows.accentGlow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _HeroRings())),
          ),
          Positioned(
            right: -18,
            bottom: -14,
            child: Icon(
              Icons.eco_rounded,
              size: 168,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: AppRadius.brPill,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.28),
                    ),
                  ),
                  child: const Text(
                    'SAME-DAY DELIVERY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Farm-picked,\nat your door.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Hand-checked produce, priced fairly, delivered cold.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 12.5,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    FilledButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/allProducts'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.accentDeep,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.brXs,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text('Shop now'),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      'Free over \$25',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Category rail mirroring the web store: the same seven categories, in the
  /// same order, with the same labels. Each tile shows that category's own
  /// first product photo, so the rail is always real catalogue imagery.
  Widget _buildCategories(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        if (state is! ProductSuccess) {
          return const SizedBox(height: 104);
        }

        final List<Widget> tiles = <Widget>[];
        for (final StoreCategory category in storeCategories) {
          final List<ProductModel> items = state.products
              .where((ProductModel product) => product.category == category.path)
              .toList();
          if (items.isEmpty) continue;
          tiles.add(
            CategoryItem(
              title: category.label,
              image: items.first.image ?? '',
              targetScreen: categoryScreen(category, items),
            ),
          );
        }

        if (tiles.isEmpty) return const SizedBox(height: 104);

        return SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: tiles.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) => tiles[index],
          ),
        );
      },
    );
  }

  /// Newest products in the catalogue, newest first - the same list the
  /// Fresh picks screen shows in full.
  Widget _buildFreshPicks(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        if (state is! ProductSuccess) {
          return const SizedBox(height: 232);
        }

        final List<ProductModel> newest = <ProductModel>[...state.products]
          ..sort((ProductModel a, ProductModel b) {
            final DateTime? left = a.createdAt;
            final DateTime? right = b.createdAt;
            if (left == null && right == null) return 0;
            if (left == null) return 1;
            if (right == null) return -1;
            return right.compareTo(left);
          });

        if (newest.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: newest.take(8).length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) => SizedBox(
              width: 158,
              child: ProductCard(product: newest[index]),
            ),
          ),
        );
      },
    );
  }

  /// Quiet closing banner that leads to the About page.
  Widget _buildAboutBanner(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.brLg,
      child: InkWell(
        borderRadius: AppRadius.brLg,
        onTap: () => Navigator.pushNamed(context, '/about'),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.outlineSoft),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: AppRadius.brXs,
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 20,
                  color: AppColors.accentDeep,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'About FreshCart',
                      style: context.type.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      'Where the catalogue comes from, and how to reach us',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsSection() {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        if (state is ProductLoading) {
          return const AppSkeletonGrid(itemCount: 4, aspectRatio: 0.62);
        }

        if (state is ProductError) {
          return AppStateView(
            icon: Icons.wifi_off_rounded,
            title: 'We could not load the shelves',
            message: friendlyError(state.message),
            tone: AppStateTone.danger,
            actionLabel: 'Try again',
            onAction: () => context.read<ProductCubit>().getProducts(),
          );
        }

        if (state is ProductSuccess) {
          final List<ProductModel> inCategory = _selectedChip == 'All'
              ? state.products
              : state.products
                    .where(
                      (ProductModel product) =>
                          product.category == _selectedChip,
                    )
                    .toList();

          final List<ProductModel> filteredProducts = _searchQuery.isEmpty
              ? inCategory
              : inCategory
                    .where(
                      (ProductModel product) =>
                          _matchesSearch(product, _searchQuery),
                    )
                    .toList();

          if (filteredProducts.isEmpty) {
            return AppStateView(
              icon: Icons.search_off_rounded,
              title: 'Nothing matched "$_searchQuery"',
              message: 'Try a shorter word, or browse a category instead.',
              tone: AppStateTone.neutral,
              dense: true,
            );
          }

          final int itemCount = filteredProducts.length.clamp(0, 30);

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.62,
            ),
            itemCount: itemCount,
            itemBuilder: (BuildContext context, int index) {
              return ProductCard(product: filteredProducts[index]);
            },
          );
        }

        return AppStateView(
          icon: Icons.inventory_2_outlined,
          title: 'No products yet',
          message: 'New stock lands here as soon as it is listed.',
          tone: AppStateTone.neutral,
          dense: true,
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: context.type.headlineSmall?.copyWith(
            fontSize: 17.5,
            letterSpacing: -0.4,
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 1),
              const Icon(Icons.chevron_right_rounded, size: 17),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.accent : AppColors.surface,
      borderRadius: AppRadius.brPill,
      child: InkWell(
        borderRadius: AppRadius.brPill,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: AppDurations.curve,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: AppRadius.brPill,
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.outlineSoft,
            ),
            boxShadow: selected ? AppShadows.accentGlow : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Two soft teal washes behind the scroll content so the page has depth
/// without any heavy glass effects.
class _AmbientWash extends StatelessWidget {
  const _AmbientWash();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned(
          top: -120,
          right: -80,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  AppColors.accentMist.withValues(alpha: 0.55),
                  AppColors.accentMist.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 420,
          left: -110,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  AppColors.oceanSoft.withValues(alpha: 0.6),
                  AppColors.oceanSoft.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroRings extends CustomPainter {
  const _HeroRings();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.86, size.height * 0.18);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.12);
    for (int i = 1; i <= 5; i++) {
      canvas.drawCircle(center, 42.0 * i, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
