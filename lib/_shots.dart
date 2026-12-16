// Screenshot harness. NOT part of the delivered app.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/product_model.dart';
import 'logic/cubit/cart_cubit.dart';
import 'logic/cubit/favorite_cubit.dart';
import 'logic/cubit/product_cubit.dart';
import 'logic/cubit/product_state.dart';
import 'theme/app_theme.dart';

import 'screens/login/login_screen.dart';
import 'screens/register/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/favorite/favorite_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/all_products/all_products.dart';
import 'screens/categories/fruits_screen.dart';
import 'screens/categories/vegetables_screen.dart';
import 'screens/categories/bakery_screen.dart';
import 'screens/categories/drinks_screen.dart';
import 'screens/categories/dairy_screen.dart';
import 'screens/categories/instant_screen.dart';
import 'screens/categories/grains_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/fresh_picks/fresh_picks_screen.dart';
import 'screens/about/about_screen.dart';
import 'screens/product_detail/product_detail_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final String shot = Uri.base.queryParameters['shot'] ?? 'home';

  final ProductCubit productCubit = ProductCubit()..getProducts();
  final CartCubit cartCubit = CartCubit();
  final FavoriteCubit favoriteCubit = FavoriteCubit();

  productCubit.stream.firstWhere((ProductState s) => s is ProductSuccess).then((
    ProductState state,
  ) {
    final List<ProductModel> products = (state as ProductSuccess).products;
    if (products.length < 20) return;
    cartCubit.addToCart(products[1]);
    cartCubit.addToCart(products[1]);
    cartCubit.addToCart(products[9]);
    cartCubit.addToCart(products[17]);
    favoriteCubit.toggleFavorite(products[2]);
    favoriteCubit.toggleFavorite(products[13]);
    favoriteCubit.toggleFavorite(products[18]);
  });

  runApp(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ProductCubit>.value(value: productCubit),
        BlocProvider<FavoriteCubit>.value(value: favoriteCubit),
        BlocProvider<CartCubit>.value(value: cartCubit),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        initialRoute: '/$shot',
        routes: <String, WidgetBuilder>{
          '/login': (BuildContext context) => const LoginScreen(),
          '/register': (BuildContext context) => const RegisterScreen(),
          '/home': (BuildContext context) => const HomeScreen(),
          '/': (BuildContext context) => const HomeScreen(),
          '/cart': (BuildContext context) => const CartScreen(),
          '/favorite': (BuildContext context) => const FavoriteScreen(),
          '/profile': (BuildContext context) => const ProfileScreen(),
          '/allProducts': (BuildContext context) => const AllProduct(),
          '/fruits': (BuildContext context) => const FruitsScreen(),
          '/vegetables': (BuildContext context) => const VegetablesScreen(),
          '/bakery': (BuildContext context) => const BakeryScreen(),
          '/drinks': (BuildContext context) => const DrinksScreen(),
          '/dairy': (BuildContext context) => const DairyScreen(),
          '/instant': (BuildContext context) => const InstantScreen(),
          '/grains': (BuildContext context) => const GrainsScreen(),
          '/orders': (BuildContext context) => const OrdersScreen(),
          '/freshPicks': (BuildContext context) => const FreshPicksScreen(),
          '/about': (BuildContext context) => const AboutScreen(),
          '/productDetail': (BuildContext context) =>
              const _DetailPreview(),
        },
      ),
    ),
  );
}

/// Opens the detail page for a real product once the catalogue has loaded.
class _DetailPreview extends StatelessWidget {
  const _DetailPreview();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (BuildContext context, ProductState state) {
        if (state is! ProductSuccess || state.products.isEmpty) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final ProductModel product = state.products.firstWhere(
          (ProductModel p) => p.title == 'Apple 1 kg',
          orElse: () => state.products.first,
        );
        return ProductDetailScreen(product: product);
      },
    );
  }
}
