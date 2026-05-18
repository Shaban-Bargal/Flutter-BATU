import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_project_team/api_service.dart';
import 'package:flutter_project_team/model.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  ProductCubit() : super(ProductInitial());

  Future<void> getProducts() async {
    emit(ProductLoading());
    try {
      final List<ProductModel> products = await ApiService().getProducts();

      final List<String> categories = products
          .map((product) => product.category ?? "General")
          .toSet()
          .toList();

      emit(
        ProductSuccess(
          products: products,
          categories:
              categories, 
        ),
      );
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }
}
