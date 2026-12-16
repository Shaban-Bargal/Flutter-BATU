import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class DrinksScreen extends StatelessWidget {
  const DrinksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Cold Drinks',
      category: 'drinks',
      tagline: 'Chilled drinks & juices',
      searchHint: 'Search cola, juice, water...',
      emptyTitle: 'No drinks in stock',
      emptyMessage: 'Chilled drinks will be restocked soon.',
    );
  }
}
