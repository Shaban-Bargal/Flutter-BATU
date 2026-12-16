import 'package:flutter/material.dart';

import '../../data/product_model.dart';
import '../../data/store_categories.dart';
import 'bakery_screen.dart';
import 'category_products_screen.dart';
import 'dairy_screen.dart';
import 'drinks_screen.dart';
import 'fruits_screen.dart';
import 'grains_screen.dart';
import 'instant_screen.dart';
import 'vegetables_screen.dart';

/// The screen that belongs to a catalogue category. Every category the web
/// store lists has its own screen; anything new the API returns falls back to
/// the shared category screen, so a new category never dead-ends.
Widget categoryScreen(StoreCategory category, List<ProductModel> items) {
  switch (category.path.toLowerCase()) {
    case 'fruits':
      return const FruitsScreen();
    case 'vegetables':
      return const VegetablesScreen();
    case 'drinks':
      return const DrinksScreen();
    case 'instant':
      return const InstantScreen();
    case 'dairy':
      return const DairyScreen();
    case 'bakery':
      return const BakeryScreen();
    case 'grains':
      return const GrainsScreen();
    default:
      return CategoryProductsScreen(
        title: category.label,
        category: category.path.toLowerCase(),
        tagline: category.label,
        searchHint: 'Search ${category.label.toLowerCase()}...',
        emptyTitle: 'Nothing in ${category.label} yet',
        emptyMessage: 'New stock lands here as soon as it is listed.',
      );
  }
}
