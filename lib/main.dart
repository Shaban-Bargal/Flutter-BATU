import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_project_team/logic/cubit/cart_cubit.dart';
import 'package:flutter_project_team/logic/cubit/cubit/favorite_cubit.dart';
import 'package:flutter_project_team/logic/cubit/product_cubit.dart';

import 'screens/login/login_screen.dart';
import 'screens/register/register_screen.dart';

import 'screens/home/home_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/favorite/favorite_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/All Products/all_products.dart';

import 'screens/products_file/fruits_screen.dart';
import 'screens/products_file/vegetables_screen.dart';
import 'screens/products_file/spices_screen.dart';
import 'screens/products_file/bakery_screen.dart';
import 'package:flutter_project_team/screens/products_file/drinks_screen.dart';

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
        // الكيوبيت المسؤول عن جلب المنتجات
        BlocProvider(create: (context) => ProductCubit()..getProducts()),
        // الكيوبيت المسؤول عن المفضلة
        BlocProvider(create: (context) => FavoriteCubit()),
        // إضافة الكيوبيت المسؤول عن السلة لحل مشكلة ProviderNotFound
        BlocProvider(create: (context) => CartCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Grocery App',
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
        ),

        initialRoute: '/login',

        routes: {
          // ✅ أضفنا مسار اللوجن والرجستر هنا
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),

          '/': (context) => const HomeScreen(),

          '/cart': (context) => const CartScreen(),
          '/favorite': (context) => const FavoriteScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/allProducts': (context) => const AllProduct(),

          '/fruits': (context) => const FruitsScreen(),
          '/vegetables': (context) => const VegetablesScreen(),
          '/spices': (context) => const SpicesScreen(),
          '/bakery': (context) => const BakeryScreen(),
          '/drinks': (context) => const DrinksScreen(),
        },
      ),
    );
  }
}
