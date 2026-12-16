import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class GrainsScreen extends StatelessWidget {
  const GrainsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Grains & Cereals',
      category: 'grains',
      tagline: 'Grains & pantry staples',
      searchHint: 'Search rice, flour, oats...',
      emptyTitle: 'No grains in stock right now',
      emptyMessage: 'Pantry staples will be restocked soon.',
    );
  }
}
