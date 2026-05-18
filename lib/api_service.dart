import 'package:dio/dio.dart';
import 'model.dart';

class ApiService {
  final Dio _dio = Dio();

  final String url =
      "https://e-commerce-website-backend-topaz.vercel.app/api/product/list";

  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> productsData = response.data['products'];

        return productsData.map((e) => ProductModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      print("Error fetching products: $e");
      throw Exception('Error: $e');
    }
  }
}
