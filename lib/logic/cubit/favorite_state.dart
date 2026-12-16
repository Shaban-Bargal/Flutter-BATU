part of 'favorite_cubit.dart';

sealed class FavoriteState {}

final class FavoriteInitial extends FavoriteState {}

final class FavoriteUpdated extends FavoriteState {
  final List<dynamic> favoriteProducts; 

  FavoriteUpdated(this.favoriteProducts);
}
