import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_project_team/logic/cubit/cart_cubit.dart';
import 'logic/cubit/favorite_cubit.dart';
import 'package:flutter_project_team/logic/cubit/product_cubit.dart';
import 'package:flutter_project_team/theme/app_theme.dart';

import 'screens/login/login_screen.dart';
import 'screens/categories/fruits_screen.dart';
import 'screens/categories/vegetables_screen.dart';
import 'screens/categories/drinks_screen.dart';
import 'screens/categories/instant_screen.dart';
import 'screens/categories/dairy_screen.dart';
import 'screens/categories/bakery_screen.dart';
import 'screens/categories/grains_screen.dart';
import 'screens/register/register_screen.dart';

import 'screens/home/home_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/favorite/favorite_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/all_products/all_products.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/fresh_picks/fresh_picks_screen.dart';
import 'screens/about/about_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ProductCubit()..getProducts()),
        BlocProvider(create: (context) => FavoriteCubit()),
        BlocProvider(create: (context) => CartCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Grocery App',
        // Ocean palette, Material 3. One theme, light only.
        theme: AppTheme.light,
        themeMode: ThemeMode.light,

        initialRoute: '/login',

        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),

          '/': (context) => const HomeScreen(),

          '/cart': (context) => const CartScreen(),
          '/favorite': (context) => const FavoriteScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/allProducts': (context) => const AllProduct(),
          '/orders': (context) => const OrdersScreen(),
          '/freshPicks': (context) => const FreshPicksScreen(),
          '/about': (context) => const AboutScreen(),

          '/fruits': (context) => const FruitsScreen(),
          '/vegetables': (context) => const VegetablesScreen(),
          '/drinks': (context) => const DrinksScreen(),
          '/instant': (context) => const InstantScreen(),
          '/dairy': (context) => const DairyScreen(),
          '/bakery': (context) => const BakeryScreen(),
          '/grains': (context) => const GrainsScreen(),
        },
      ),
    );
  }
}
