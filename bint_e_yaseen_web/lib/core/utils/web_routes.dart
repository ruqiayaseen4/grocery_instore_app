import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
import '../../viewmodels/auth_viewmodel.dart';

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

  /// These routes require the user to be signed in.
  /// Guests will be redirected to SignInScreen and sent back after login.
  static const List<String> _protectedRoutes = [
    cart,
    checkout,
    orderHistory,
    orderTracking,
    profile,
  ];

  static Route<dynamic> generateRoute(RouteSettings settings) {
    // ── Auth Guard ────────────────────────────────────────────────────────
    if (_protectedRoutes.contains(settings.name)) {
      return MaterialPageRoute(
        settings: settings,
        builder: (context) {
          final authVM = Provider.of<AuthViewModel>(context, listen: false);

          if (authVM.currentUser == null) {
            // Guest trying to access a protected page → redirect to sign-in
            // After signing in they will be sent to the page they wanted
            return SignInScreen(redirectRoute: settings.name);
          }

          // User is signed in → build the requested screen normally
          return _buildScreen(settings);
        },
      );
    }

    // ── Public routes (no auth needed) ───────────────────────────────────
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => _buildScreen(settings),
    );
  }

  /// Builds the actual screen widget for a given route.
  static Widget _buildScreen(RouteSettings settings) {
    switch (settings.name) {
      case signIn:
        final args = settings.arguments;
        final redirect = args is String ? args : null;
        return SignInScreen(redirectRoute: redirect);

      case signUp:
        return const SignUpScreen();

      case forgotPassword:
        return const ForgotPasswordScreen();

      case home:
        return const HomeScreen();

      case products:
        return const ProductListingScreen();

      case productDetail:
        final productId = settings.arguments as String?;
        return ProductDetailScreen(productId: productId ?? '');

      case cart:
        return const CartScreen();

      case checkout:
        return const CheckoutScreen();

      case orderHistory:
        return const OrderHistoryScreen();

      case orderTracking:
        final orderId = settings.arguments as String?;
        return OrderTrackingScreen(orderId: orderId ?? '');

      case profile:
        return const ProfileScreen();

      default:
        return const Scaffold(
          body: Center(
            child: Text('Page not found!', style: TextStyle(fontSize: 20)),
          ),
        );
    }
  }
}