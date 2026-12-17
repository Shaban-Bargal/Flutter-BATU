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

  Future<List<OrderModel>> getOrders() async {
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
      _rethrow(e);
    }
  }

  Future<Map<String, dynamic>?> savedAddress() async {
    try {
      final Response<dynamic> response = await _dio.get("$_base/address/get");
      final Object? data = response.data;

      if (data is Map && data['addresses'] is List) {
        final List<dynamic> addresses = data['addresses'] as List;
        if (addresses.isEmpty) return null;
        final Object? latest = addresses.last;
        if (latest is Map && latest['_id'] != null) {
          return Map<String, dynamic>.from(latest);
        }
      }
      return null;
    } on DioException catch (e) {
      _rethrow(e);
    }
  }

  Future<String> addAddress(Map<String, dynamic> address) async {
    try {
      await _dio.post(
        "$_base/address/add",
        data: <String, dynamic>{'address': address},
      );
    } on DioException catch (e) {
      _rethrow(e);
    }

    final Map<String, dynamic>? saved = await savedAddress();
    final Object? id = saved?['_id'];
    if (id == null) {
      throw Exception('We could not save your delivery details.');
    }
    return id.toString();
  }

  Future<OrderModel> placeOrder({
    required List<ProductModel> items,
    required String addressId,
  }) async {
    try {
      final Response<dynamic> response = await _dio.post(
        "$_base/order/cod",
        data: <String, dynamic>{
          'items': items
              .map(
                (ProductModel item) => <String, dynamic>{
                  'product': item.id,
                  'quantity': item.quantity ?? 1,
                },
              )
              .toList(),
          'address': addressId,
          'paymentType': 'COD',
        },
      );

      final Object? data = response.data;
      if (data is Map && data['order'] is Map) {
        return OrderModel.fromJson(
          Map<String, dynamic>.from(data['order'] as Map),
        );
      }
      throw Exception('We could not place your order.');
    } on DioException catch (e) {
      _rethrow(e);
    }
  }

  Never _rethrow(DioException error) {
    if (error.response?.statusCode == 401) {
      ApiSession.instance.clear();
      throw const NotSignedInException();
    }
    throw Exception(_messageFor(error));
  }

  String _messageFor(DioException error) {
    final Object? data = error.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection.';
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'The store took too long to answer. Try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}

class NotSignedInException implements Exception {
  const NotSignedInException();

  @override
  String toString() => 'Not signed in';
}
