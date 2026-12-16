/// One catalogue product, exactly as the backend returns it.
class ProductModel {
  String? id;
  String? title;
  String? description;
  String? image;
  double? price;
  double? offerPrice;
  String? category;
  int? quantity;

  ProductModel({
    this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.price,
    this.offerPrice,
    this.category,
    this.quantity,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    id = json['_id']?.toString();
    title = json['name']?.toString() ?? "No Name";

    description = json['description'] is List
        ? (json['description'] as List).join(", ")
        : json['description']?.toString() ?? "";

    category = json['category']?.toString() ?? "General";

    if (json['images'] is List && (json['images'] as List).isNotEmpty) {
      image = json['images'][0].toString();
    } else {
      image = "";
    }

    price = double.tryParse(json['price']?.toString() ?? '');
    offerPrice = json['offerPrice'] == null
        ? null
        : double.tryParse(json['offerPrice'].toString());

    quantity = 1;
  }

  /// The one price the app shows, everywhere. The catalogue's [price] is the
  /// price; [offerPrice] is only a fallback for a product that carries no
  /// price at all, so a card never renders blank.
  double get displayPrice {
    if (price != null && price! > 0) return price!;
    if (offerPrice != null && offerPrice! > 0) return offerPrice!;
    return 0;
  }

  /// Basket lines are copies. Changing a quantity must never reach back into
  /// the catalogue instance held by the product list.
  ProductModel copyWith({int? quantity}) => ProductModel(
        id: id,
        title: title,
        description: description,
        image: image,
        price: price,
        offerPrice: offerPrice,
        category: category,
        quantity: quantity ?? this.quantity,
      );
}
