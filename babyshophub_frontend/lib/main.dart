
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'services/boutique_store.dart';

import 'screens/home/home_screen.dart';
import 'screens/products/products_screen.dart';
import 'screens/wishlist/wishlist_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/tracking/tracking_order_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() {
  runApp(
    ShopScope(
      notifier: BoutiqueStore(),
      child: const BabyShopHubApp(),
    ),
  );
}

class BabyShopHubApp extends StatelessWidget {
  const BabyShopHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BabyShopHub',
      debugShowCheckedModeBanner: false,

      // Global app theme
      theme: AppTheme.lightTheme,

      initialRoute: '/',

      routes: {
        '/': (context) => const HomeScreen(),
        '/products': (context) => const ProductsScreen(),
        '/wishlist': (context) => const WishlistScreen(),
        '/cart': (context) => const CartScreen(),
        '/track': (context) => const TrackingOrderScreen(),
        '/profile': (context) => const ProfileScreen(),
      },

      onUnknownRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (context) => const HomeScreen(),
      ),
    );
  }
}
