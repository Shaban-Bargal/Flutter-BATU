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

  /// What the shopper actually pays: the offer price when the catalogue has
  /// one, the list price otherwise. The web store shows the same two numbers,
  /// with [price] struck through.
  double get effectivePrice => offerPrice ?? price ?? 0;

  bool get hasOffer =>
      offerPrice != null && price != null && offerPrice! < price!;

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
