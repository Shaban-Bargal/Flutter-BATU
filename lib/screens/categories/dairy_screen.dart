import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class DairyScreen extends StatelessWidget {
  const DairyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Dairy Products',
      category: 'dairy',
      tagline: 'Milk, eggs & cheese',
      searchHint: 'Search milk, paneer, cheese...',
      emptyTitle: 'No dairy in stock',
      emptyMessage: 'Fresh dairy will be restocked soon.',
    );
  }
}
