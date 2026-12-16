import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class InstantScreen extends StatelessWidget {
  const InstantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Instant Food',
      category: 'instant',
      tagline: 'Ready in minutes',
      searchHint: 'Search noodles, soup, snacks...',
      emptyTitle: 'No instant food in stock',
      emptyMessage: 'Instant meals will be restocked soon.',
    );
  }
}
