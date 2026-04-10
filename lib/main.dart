import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:firedart/firedart.dart';

import 'core/theme/app_theme.dart';

// Services
import 'services/hive_token_store.dart';

// ViewModels
import 'viewmodels/splash_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'viewmodels/pos_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'viewmodels/customer_viewmodel.dart';

// Views
import 'views/splash_screen.dart';

const String firebaseApiKey = 'AIzaSyBt08VUJWoWDspaDrlsO__ir6kKzg2xcsQ';
const String firebaseProjectId = 'bint-e-yaseen-grocery-store';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('===== APP STARTED =====');

  // Hive Setup for Desktop
  final hivePath = '${Platform.environment['USERPROFILE']}\\Desktop\\bint_hive';
  final dir = Directory(hivePath);
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  Hive.init(hivePath);

  // Token Store
  late TokenStore tokenStore;
  try {
    tokenStore = await HiveTokenStore.create();
    print('✅ Hive TokenStore ready');
  } catch (e) {
    print('Hive failed → using VolatileStore: $e');
    tokenStore = VolatileStore();
  }

  // Firedart Initialization for Desktop
  try {
    // FirebaseAuth.initialize requires: (apiKey, tokenStore)
    FirebaseAuth.initialize(firebaseApiKey, tokenStore);
    // Firestore.initialize requires: (projectId)
    Firestore.initialize(firebaseProjectId);
    print('✅ Firedart (Desktop) initialized successfully');
  } catch (e) {
    print('❌ Firedart init failed: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SplashViewModel()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => DashboardViewModel()),
        ChangeNotifierProvider(create: (_) => POSViewModel()),
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProvider(create: (_) => CustomerViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Grocery Instore App',
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}