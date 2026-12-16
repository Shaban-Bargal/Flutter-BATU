/// The shop's categories, mirrored from the GreenCart web store
/// (`client/src/assets/assets.js`): same API values, same display labels, same
/// order. Change them here and every screen follows.
class StoreCategory {
  const StoreCategory(this.path, this.label);

  /// Value used by the backend `category` field.
  final String path;

  /// Label the web store shows for it.
  final String label;
}

const List<StoreCategory> storeCategories = <StoreCategory>[
  StoreCategory('Vegetables', 'Organic veggies'),
  StoreCategory('Fruits', 'Fresh Fruits'),
  StoreCategory('Drinks', 'Cold Drinks'),
  StoreCategory('Instant', 'Instant Food'),
  StoreCategory('Dairy', 'Dairy Products'),
  StoreCategory('Bakery', 'Bakery & Breads'),
  StoreCategory('Grains', 'Grains & Cereals'),
];

StoreCategory categoryByPath(String path) {
  for (final StoreCategory category in storeCategories) {
    if (category.path.toLowerCase() == path.toLowerCase()) return category;
  }
  return StoreCategory(path, path);
}
