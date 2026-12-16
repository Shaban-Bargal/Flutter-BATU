import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class VegetablesScreen extends StatelessWidget {
  const VegetablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Organic veggies',
      category: 'vegetables',
      tagline: 'Fresh farm vegetables',
      searchHint: 'Search tomatoes, carrots, spinach...',
      emptyTitle: 'No vegetables available at the moment',
      emptyMessage: 'Fresh farm vegetables will be stocked here soon.',
    );
  }
}
