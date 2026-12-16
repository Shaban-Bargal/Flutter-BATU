import 'package:flutter/material.dart';

import 'category_products_screen.dart';

class BakeryScreen extends StatelessWidget {
  const BakeryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryProductsScreen(
      title: 'Bakery & Breads',
      category: 'bakery',
      tagline: 'Fresh from the oven',
      searchHint: 'Search bread, croissants, cakes...',
      emptyTitle: 'No bakery items right now',
      emptyMessage: 'Fresh bakes land here every morning.',
    );
  }
}
