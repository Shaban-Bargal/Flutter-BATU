import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class FruitsScreen extends StatelessWidget {
  const FruitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Fruits',
      category: 'fruits',
      tagline: 'Fresh organic fruits',
      searchHint: 'Search apples, bananas, berries...',
      emptyTitle: 'No fruits available at the moment',
      emptyMessage: 'Fresh seasonal fruits will be stocked here soon.',
    );
  }
}
