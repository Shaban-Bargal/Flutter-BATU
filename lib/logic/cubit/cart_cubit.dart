import 'package:flutter_bloc/flutter_bloc.dart'; // حلت مشكلة Cubit و emit
import 'package:flutter_project_team/model.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final List<ProductModel> _cartItems = [];

  List<ProductModel> get cartItems => _cartItems;

  void addToCart(ProductModel product) {
    // البحث عن المنتج بالـ id
    final index = _cartItems.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      _cartItems[index].quantity = (_cartItems[index].quantity ?? 0) + 1;
    } else {
      product.quantity = 1;
      _cartItems.add(product);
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
        _cartItems[index].quantity = _cartItems[index].quantity! - 1;
      } else {
        _cartItems.removeAt(index);
      }
      emit(CartUpdated(List.from(_cartItems), totalPrice));
    }
  }

  double get totalPrice {
    double total = 0.0;
    for (var item in _cartItems) {
      double price = double.tryParse(item.price.toString()) ?? 0.0;
      int qty = item.quantity ?? 1;
      total += price * qty;
    }
    return total;
  }
}
