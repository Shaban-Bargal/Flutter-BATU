import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The app's single bottom navigation bar.
///
/// Every screen keeps its own `onTap` routing (they differ: home pushes, cart
/// replaces, profile sends index 0 to the catalogue), so this widget only owns
/// the look.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.floating = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Home floats the bar over the content with a soft shadow; the inner screens
  /// dock it to the bottom edge with a hairline border.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final Widget nav = NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: const <Widget>[
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border_rounded),
          selectedIcon: Icon(Icons.favorite_rounded),
          label: 'Saved',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_cart_outlined),
          selectedIcon: Icon(Icons.shopping_cart_rounded),
          label: 'Basket',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'Orders',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );

    if (floating) {
      return SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.brLg,
            boxShadow: AppShadows.bar,
            border: Border.all(color: AppColors.outlineSoft),
          ),
          clipBehavior: Clip.antiAlias,
          child: nav,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.outlineSoft),
        ),
        boxShadow: AppShadows.bar,
      ),
      child: SafeArea(top: false, child: nav),
    );
  }
}
