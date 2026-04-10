import 'package:flutter/material.dart';
import '../../views/dashboard_screen.dart';
import '../../views/pos_screen.dart';
import '../../views/inventory_screens.dart';

class RoleRouter {
  /// Returns the correct home screen based on user role
  static Widget getHomeForRole(String? role) {
    switch (role) {
      case 'admin':
      case 'manager':
        return const DashboardScreen();
      case 'cashier':
        return const POSScreen();
      case 'staff':
        return const InventoryScreen();
      default:
        return const DashboardScreen();
    }
  }

  static void navigateByRole(BuildContext context, String? role) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => getHomeForRole(role)),
    );
  }
}