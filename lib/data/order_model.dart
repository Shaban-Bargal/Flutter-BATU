/// One order as `GET /api/order/user` returns it.
class OrderModel {
  OrderModel.fromJson(Map<String, dynamic> json)
    : id = json['_id']?.toString(),
      status = json['status']?.toString() ?? 'order placed',
      paymentType = json['paymentType']?.toString() ?? '',
      isPaid = json['isPaid'] == true,
      amount = double.tryParse(json['amount']?.toString() ?? '') ?? 0,
      createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      items = (json['items'] is List ? json['items'] as List : <dynamic>[])
          .whereType<Map<dynamic, dynamic>>()
          .map(OrderItem.fromJson)
          .toList();

  final String? id;
  final String status;
  final String paymentType;
  final bool isPaid;
  final double amount;
  final DateTime? createdAt;
  final List<OrderItem> items;
}

class OrderItem {
  OrderItem.fromJson(Map<dynamic, dynamic> json)
    : quantity = int.tryParse(json['quantity']?.toString() ?? '') ?? 1,
      name = json['product'] is Map
          ? (json['product']['name']?.toString() ?? 'Item')
          : 'Item',
      image = json['product'] is Map && json['product']['images'] is List
          ? (json['product']['images'] as List).firstOrNull?.toString()
          : null;

  final int quantity;
  final String name;
  final String? image;
}
