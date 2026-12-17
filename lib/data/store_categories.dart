class StoreCategory {
  const StoreCategory(this.path, this.label);

  final String path;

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
