import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_project_team/logic/cubit/cart_cubit.dart';
import 'package:flutter_project_team/logic/cubit/cubit/favorite_cubit.dart';
import 'package:flutter_project_team/model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  static const Color _primaryGreen = Color(0xFF16A34A);
  static const Color _darkGreen = Color(0xFF064E3B);
  static const Color _mintGlow = Color(0xFF4ADE80);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoriteCubit, FavoriteState>(
      builder: (context, favState) {
        return BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            final bool isFav = context.read<FavoriteCubit>().isFavorite(
              product,
            );

            final bool isInCart = context.read<CartCubit>().cartItems.any(
              (item) => item.id == product.id,
            );

            final String imageUrl = (product.image ?? '').trim();

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _mintGlow.withValues(alpha: 0.22),
                    Colors.white.withValues(alpha: 0.65),
                    _primaryGreen.withValues(alpha: 0.16),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _darkGreen.withValues(alpha: 0.12),
                    blurRadius: 22,
                    spreadRadius: -2,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(1.2), // سماكة إطار الزجاج المضيء
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.78),
                          Colors.white.withValues(alpha: 0.46),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.75),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // منطقة الصورة الزجاجية العلوية
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            _mintGlow.withValues(alpha: 0.18),
                                            _primaryGreen.withValues(
                                              alpha: 0.08,
                                            ),
                                          ],
                                        ),
                                      ),
                                      child: imageUrl.isEmpty
                                          ? _buildGlassFallback()
                                          : Image.network(
                                              imageUrl,
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                              loadingBuilder:
                                                  (
                                                    context,
                                                    child,
                                                    loadingProgress,
                                                  ) {
                                                    if (loadingProgress ==
                                                        null) {
                                                      return child;
                                                    }
                                                    return const Center(
                                                      child: SizedBox(
                                                        width: 22,
                                                        height: 22,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2.2,
                                                              color:
                                                                  _primaryGreen,
                                                            ),
                                                      ),
                                                    );
                                                  },
                                              errorBuilder:
                                                  (context, error, stackTrace) =>
                                                      _buildGlassFallback(),
                                            ),
                                    ),
                                  ),
                                ),

                                // شارة زجاجية لحالة السلة
                                if (isInCart)
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: _buildGlassPill(
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: _primaryGreen,
                                            size: 13,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            "In Cart",
                                            style: TextStyle(
                                              color: Color(0xFF0F172A),
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                // زر المفضلة الزجاجي العائم
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: _buildGlassIconButton(
                                    onTap: () {
                                      context
                                          .read<FavoriteCubit>()
                                          .toggleFavorite(product);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).hideCurrentSnackBar();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          duration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: isFav
                                              ? const Color(0xFF0F172A)
                                              : const Color(0xFFDC2626),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          content: Text(
                                            isFav
                                                ? "Removed ❌"
                                                : "Added ❤️",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      isFav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 18,
                                      color: isFav
                                          ? const Color(0xFFEF4444)
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // الجزء الزجاجي السفلي: الاسم + السعر + زر الإضافة للسلة
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 2, 12, 11),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.title ?? "No Name",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                        color: Color(0xFF0F172A),
                                        letterSpacing: -0.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _primaryGreen.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.6,
                                          ),
                                          width: 0.8,
                                        ),
                                      ),
                                      child: Text(
                                        "\$${product.price}",
                                        style: const TextStyle(
                                          color: _darkGreen,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // زر إضافة للسلة بطابع زجاجي لامع
                                SizedBox(
                                  width: double.infinity,
                                  height: 34,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: isInCart
                                            ? [
                                                Colors.white.withValues(
                                                  alpha: 0.85,
                                                ),
                                                _mintGlow.withValues(
                                                  alpha: 0.25,
                                                ),
                                              ]
                                            : [
                                                _primaryGreen.withValues(
                                                  alpha: 0.92,
                                                ),
                                                _darkGreen.withValues(
                                                  alpha: 0.92,
                                                ),
                                              ],
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.65,
                                        ),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _primaryGreen.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        context.read<CartCubit>().addToCart(
                                          product,
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).hideCurrentSnackBar();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            backgroundColor: _primaryGreen,
                                            duration: const Duration(
                                              milliseconds: 500,
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            content: const Text(
                                              "Added to cart! 🛒",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        foregroundColor: isInCart
                                            ? _darkGreen
                                            : Colors.white,
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            isInCart
                                                ? Icons.shopping_cart_rounded
                                                : Icons
                                                      .add_shopping_cart_rounded,
                                            size: 15,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            isInCart
                                                ? "In Cart (+1)"
                                                : "Add to Cart",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGlassPill({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildGlassIconButton({
    required VoidCallback onTap,
    required Widget child,
  }) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.white.withValues(alpha: 0.72),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 1,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassFallback() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            color: _darkGreen.withValues(alpha: 0.45),
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            "No image",
            style: TextStyle(
              color: _darkGreen.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}