import 'package:dio/dio.dart';

import 'api_session.dart';
import 'order_model.dart';
import 'product_model.dart';

class ApiService {
  final Dio _dio = buildDio();

  static const String _base =
      "https://e-commerce-website-backend-topaz.vercel.app/api";

  Future<List<ProductModel>> getProducts() async {
    try {
      final Response<dynamic> response = await _dio.get("$_base/product/list");

      if (response.statusCode == 200) {
        final List<dynamic> productsData = response.data['products'];
        return productsData.map((e) => ProductModel.fromJson(e)).toList();
      }
      throw Exception('Failed to load products');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// The signed-in shopper's orders. Requires a session: the endpoint is
  /// guarded by the `token` cookie, so this throws [NotSignedInException] when
  /// there is no cookie to send.
  Future<List<OrderModel>> getOrders() async {
    if (!ApiSession.instance.isSignedIn) {
      throw const NotSignedInException();
    }

    try {
      final Response<dynamic> response = await _dio.get("$_base/order/user");

      if (response.statusCode == 401) {
        ApiSession.instance.clear();
        throw const NotSignedInException();
      }
      if (response.statusCode == 200 && response.data['orders'] is List) {
        return (response.data['orders'] as List)
            .whereType<Map<String, dynamic>>()
            .map(OrderModel.fromJson)
            .toList();
      }
      throw Exception('Failed to load orders');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        ApiSession.instance.clear();
        throw const NotSignedInException();
      }
      throw Exception('Error: $e');
    }
  }
}

class NotSignedInException implements Exception {
  const NotSignedInException();

  @override
  String toString() => 'Not signed in';
}
