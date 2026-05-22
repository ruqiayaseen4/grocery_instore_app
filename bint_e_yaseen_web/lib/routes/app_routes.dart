import 'package:flutter/material.dart';

import '../../views/auth/sign_in_screen.dart';
import '../../views/auth/sign_up_screen.dart';
import '../../views/auth/forgot_password_screen.dart';
import '../../views/home/home_screen.dart';
import '../../views/products/product_listing_screen.dart';
import '../../views/products/product_detail_screen.dart';
import '../../views/cart/cart_screen.dart';
import '../../views/checkout/checkout_screen.dart';
import '../../views/orders/order_history_screen.dart';
import '../../views/orders/order_tracking_screen.dart';
import '../../views/profile/profile_screen.dart';

class AppRoutes {
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String products = '/products';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderHistory = '/order-history';
  static const String orderTracking = '/order-tracking';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case signIn:
        return MaterialPageRoute(builder: (_) => const SignInScreen());
      case signUp:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case products:
        return MaterialPageRoute(builder: (_) => const ProductListingScreen());
      case productDetail:
        final productId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(productId: productId ?? ''),
        );
      case cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case checkout:
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());
      case orderHistory:
        return MaterialPageRoute(builder: (_) => const OrderHistoryScreen());
      case orderTracking:
        final orderId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => OrderTrackingScreen(orderId: orderId ?? ''),
        );
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page not found!', style: TextStyle(fontSize: 20)),
            ),
          ),
        );
    }
  }
}