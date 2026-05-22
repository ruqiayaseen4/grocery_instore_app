import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/web_routes.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'viewmodels/category_viewmodel.dart';
import 'viewmodels/checkout_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/order_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/promotion_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => OrderViewModel()),
        ChangeNotifierProvider(create: (_) => CheckoutViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => PromotionViewModel()),
      ],
      child: MaterialApp(
        title: 'Bint-e-Yaseen Grocery',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkGlassTheme,
        initialRoute: '/home', // ← CHANGED: guests land on home, not sign-in
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}