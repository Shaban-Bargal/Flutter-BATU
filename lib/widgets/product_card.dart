import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_project_team/logic/cubit/cart_cubit.dart';
import 'package:flutter_project_team/logic/cubit/cubit/favorite_cubit.dart';
import 'package:flutter_project_team/model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // استخدمنا BlocBuilder لمراقبة حالتي المفضلة والسلة معاً
    return BlocBuilder<FavoriteCubit, FavoriteState>(
      builder: (context, favState) {
        return BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            // فحص هل المنتج في المفضلة؟
            final bool isFav = context.read<FavoriteCubit>().isFavorite(
              product,
            );

            // فحص هل المنتج موجود في السلة حالياً؟
            final bool isInCart = context.read<CartCubit>().cartItems.any(
              (item) => item.id == product.id,
            );

            return Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: Image.network(
                        product.image ?? "",
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.title ?? "No Name",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "\$${product.price}",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // زرار المفضلة
                      IconButton(
                        onPressed: () {
                          context.read<FavoriteCubit>().toggleFavorite(product);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(
                                milliseconds: 500,
                              ), // تقليل الوقت لسرعة الاستجابة
                              content: Text(isFav ? "Removed ❌" : "Added ❤️"),
                            ),
                          );
                        },
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : null,
                        ),
                      ),
                      // زرار السلة المعدل
                      IconButton(
                        onPressed: () {
                          context.read<CartCubit>().addToCart(product);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.green,
                              duration: Duration(
                                milliseconds: 500,
                              ), // وقت قصير جداً للتنبيه فقط
                              content: Text("Added to cart! 🛒"),
                              // حذفنا الـ action (الزرار) بناءً على طلبك
                            ),
                          );
                        },
                        // تغيير شكل ولون الأيقونة لو المنتج في السلة
                        icon: Icon(
                          isInCart
                              ? Icons.shopping_cart
                              : Icons.shopping_cart_outlined,
                          color: isInCart ? Colors.green : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
