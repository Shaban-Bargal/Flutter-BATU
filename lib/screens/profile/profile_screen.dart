import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubit/cart_cubit.dart';
import '../../logic/cubit/favorite_cubit.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfilePage();
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.lg,
        title: Text(
          'Profile',
          style: context.type.headlineLarge?.copyWith(letterSpacing: -0.5),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildProfileHeader(context),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Account & shopping',
                style: context.type.titleLarge?.copyWith(fontSize: 15),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildMenuCard(context),
              const SizedBox(height: AppSpacing.xl),
              _buildSignOutButton(context),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Text(
                  'FreshCart · v1.0.0',
                  style: context.type.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 3,
        onTap: (int index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/allProducts');
          }
          if (index == 1) Navigator.pushNamed(context, '/favorite');
          if (index == 2) Navigator.pushNamed(context, '/cart');
          if (index == 3) return;
        },
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.brXl,
        boxShadow: AppShadows.accentGlow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -26,
            top: -30,
            child: Icon(
              Icons.eco_rounded,
              size: 130,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 62,
                    height: 62,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.4,
                      ),
                    ),
                    child: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person_rounded,
                        size: 30,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: AppRadius.brPill,
                          ),
                          child: const Text(
                            'FRESH MEMBER',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Happy Shopper',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Welcome to your grocery profile',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  BlocBuilder<FavoriteCubit, FavoriteState>(
                    builder: (BuildContext context, FavoriteState state) {
                      return _StatPill(
                        value:
                            '${context.read<FavoriteCubit>().favoriteProducts.length}',
                        label: 'saved',
                      );
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  BlocBuilder<CartCubit, CartState>(
                    builder: (BuildContext context, CartState state) {
                      return _StatPill(
                        value: '${context.read<CartCubit>().cartItems.length}',
                        label: 'in basket',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outlineSoft),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: <Widget>[
          _buildListTile(
            context,
            icon: Icons.favorite_rounded,
            iconColor: context.semantic.heart,
            badgeBg: context.semantic.dangerContainer,
            title: 'Wishlist',
            subtitle: 'View your saved items',
            routeName: '/favorite',
          ),
          const Divider(height: 1, indent: 68, endIndent: AppSpacing.md),
          _buildListTile(
            context,
            icon: Icons.shopping_basket_rounded,
            iconColor: AppColors.accent,
            badgeBg: AppColors.accentSoft,
            title: 'My basket',
            subtitle: 'Check items ready for checkout',
            routeName: '/cart',
          ),
          const Divider(height: 1, indent: 68, endIndent: AppSpacing.md),
          _buildListTile(
            context,
            icon: Icons.receipt_long_rounded,
            iconColor: AppColors.warning,
            badgeBg: AppColors.warningSoft,
            title: 'My orders',
            subtitle: 'Track what you have ordered',
            routeName: '/orders',
          ),
          const Divider(height: 1, indent: 68, endIndent: AppSpacing.md),
          _buildListTile(
            context,
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.ocean,
            badgeBg: AppColors.oceanSoft,
            title: 'About & contact',
            subtitle: 'The shop, the catalogue and how to reach us',
            routeName: '/about',
          ),
        ],
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: context.semantic.danger,
          side: BorderSide(
            color: context.semantic.danger.withValues(alpha: 0.32),
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
        ),
        onPressed: () async {
          final bool? shouldLogout = await showDialog<bool>(
            context: context,
            builder: (BuildContext dialogContext) => AlertDialog(
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.brXl,
              ),
              title: const Text('Sign out?'),
              content: const Text(
                'Are you sure you want to sign out of your account?',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: dialogContext.semantic.danger,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.brXs,
                    ),
                  ),
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Sign out'),
                ),
              ],
            ),
          );

          if (shouldLogout == true && context.mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
          }
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.logout_rounded, size: 19),
            SizedBox(width: AppSpacing.xs),
            Text(
              'Sign out',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color badgeBg,
    required String title,
    required String subtitle,
    required String routeName,
  }) {
    return ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: AppRadius.brXs,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: context.type.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle, style: context.type.bodySmall),
      trailing: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.brXs,
        ),
        child: const Icon(
          Icons.chevron_right_rounded,
          size: 17,
          color: AppColors.textSecondary,
        ),
      ),
      onTap: () {
        Navigator.pushNamed(context, routeName);
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: AppRadius.brPill,
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
