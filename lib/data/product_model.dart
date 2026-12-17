class ProductModel {
  String? id;
  String? title;
  String? description;
  String? image;
  double? price;
  double? offerPrice;
  String? category;
  int? quantity;
  DateTime? createdAt;

  List<String> descriptionLines = const <String>[];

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

    if (json['description'] is List) {
      descriptionLines = (json['description'] as List)
          .map((dynamic line) => line.toString().trim())
          .where((String line) => line.isNotEmpty)
          .toList();
      description = descriptionLines.join(", ");
    } else {
      description = json['description']?.toString() ?? "";
      descriptionLines = (description ?? '').isEmpty
          ? const <String>[]
          : <String>[description ?? ''];
    }

    createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '');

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

  double get displayPrice {
    if (price != null && price! > 0) return price!;
    if (offerPrice != null && offerPrice! > 0) return offerPrice!;
    return 0;
  }

  ProductModel copyWith({int? quantity}) => ProductModel(
        id: id,
        title: title,
        description: description,
        image: image,
        price: price,
        offerPrice: offerPrice,
        category: category,
        quantity: quantity ?? this.quantity,
      )..createdAt = createdAt
       ..descriptionLines = descriptionLines;
}
