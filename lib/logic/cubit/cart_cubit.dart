import 'package:flutter_bloc/flutter_bloc.dart'; // حلت مشكلة Cubit و emit
import '../../data/product_model.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final List<ProductModel> _cartItems = [];

  List<ProductModel> get cartItems => _cartItems;

  /// Adds a copy of the catalogue product, never the catalogue instance
  /// itself: changing a quantity in the basket must not change the product in
  /// the home grid, a category screen or the search results.
  void addToCart(ProductModel product) {
    final int index = _cartItems.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      final int quantity = (_cartItems[index].quantity ?? 1) + 1;
      _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
    } else {
      _cartItems.add(product.copyWith(quantity: 1));
    }

    emit(CartUpdated(List.from(_cartItems), totalPrice));
  }

  void removeFromCart(ProductModel product) {
    _cartItems.removeWhere((item) => item.id == product.id);
    emit(CartUpdated(List.from(_cartItems), totalPrice));
  }

  void decreaseQuantity(ProductModel product) {
    final index = _cartItems.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      if ((_cartItems[index].quantity ?? 1) > 1) {
        _cartItems[index] = _cartItems[index]
            .copyWith(quantity: (_cartItems[index].quantity ?? 1) - 1);
      } else {
        _cartItems.removeAt(index);
      }
      emit(CartUpdated(List.from(_cartItems), totalPrice));
    }
  }

  double get totalPrice {
    double total = 0.0;
    for (var item in _cartItems) {
      double price = item.effectivePrice;
      int qty = item.quantity ?? 1;
      total += price * qty;
    }
    return total;
  }
}
