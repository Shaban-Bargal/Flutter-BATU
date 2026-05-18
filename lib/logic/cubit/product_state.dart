import 'package:flutter_project_team/model.dart';

sealed class ProductState {}

final class ProductInitial extends ProductState {}

final class ProductLoading extends ProductState {}

final class ProductSuccess extends ProductState {
  final List<ProductModel> products;
  final List<String> categories; 

  ProductSuccess({
    required this.products,
    required this.categories,
  });
}

final class ProductError extends ProductState {
  final String message;
  ProductError({required this.message});
}
