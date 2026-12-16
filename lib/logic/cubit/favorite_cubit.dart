import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/product_model.dart';

part 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  FavoriteCubit() : super(FavoriteInitial());

  final List<ProductModel> _favoriteProducts = [];

  List<ProductModel> get favoriteProducts => _favoriteProducts;

  void toggleFavorite(ProductModel product) {
    final isExist = _favoriteProducts.any(
      (element) => element.id == product.id,
    );

    if (isExist) {
      _favoriteProducts.removeWhere((element) => element.id == product.id);
    } else {
      _favoriteProducts.add(product);
    }

    emit(FavoriteUpdated(List.from(_favoriteProducts)));
  }

  bool isFavorite(ProductModel product) {
    return _favoriteProducts.any((element) => element.id == product.id);
  }
}
