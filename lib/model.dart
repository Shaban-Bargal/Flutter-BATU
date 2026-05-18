class ProductModel {
  String? id;
  String? title;
  String? description;
  String? image;
  double? price;
  String? category;
  int? quantity; // ✅ 1. أضف هذا المتغير هنا

  ProductModel({
    this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.price,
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

    price = double.tryParse(json['price'].toString()) ?? 0.0;

    quantity = 1;
  }
}
