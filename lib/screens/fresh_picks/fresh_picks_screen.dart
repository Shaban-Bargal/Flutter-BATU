import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/product_model.dart';
import '../../logic/cubit/product_cubit.dart';
import '../../logic/cubit/product_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';

/// Newest products in the catalogue, newest first.
///
/// The backend stamps every product with `createdAt`, so this is a real
/// "what just landed" list rather than a curated or seeded one.
class FreshPicksScreen extends StatelessWidget {
  const FreshPicksScreen({super.key});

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
          'Fresh picks',
          style: context.type.headlineMedium?.copyWith(letterSpacing: -0.4),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ProductCubit, ProductState>(
          builder: (BuildContext context, ProductState state) {
            if (state is ProductLoading) {
              return const AppSkeletonGrid(itemCount: 6, aspectRatio: 0.62);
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
              final List<ProductModel> newest = <ProductModel>[
                ...state.products,
              ]..sort((ProductModel a, ProductModel b) {
                  final DateTime? left = a.createdAt;
                  final DateTime? right = b.createdAt;
                  if (left == null && right == null) return 0;
                  if (left == null) return 1;
                  if (right == null) return -1;
                  return right.compareTo(left);
                });

              if (newest.isEmpty) {
                return const AppStateView(
                  icon: Icons.inventory_2_outlined,
                  title: 'Nothing new yet',
                  message: 'New stock lands here as soon as it is listed.',
                  tone: AppStateTone.neutral,
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: Text(
                      'The ${newest.length} most recently listed products',
                      style: context.type.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.xxl,
                      ),
                      physics: const BouncingScrollPhysics(),
                      itemCount: newest.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                            childAspectRatio: 0.62,
                          ),
                      itemBuilder: (BuildContext context, int index) =>
                          ProductCard(product: newest[index]),
                    ),
                  ),
                ],
              );
            }

            return const AppStateView(
              icon: Icons.inventory_2_outlined,
              title: 'No products yet',
              message: 'New stock lands here as soon as it is listed.',
              tone: AppStateTone.neutral,
            );
          },
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (int index) {
          if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
          }
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}
