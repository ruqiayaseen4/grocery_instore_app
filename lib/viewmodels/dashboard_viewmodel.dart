import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../services/product_service.dart';
import '../services/customer_service.dart';

class DashboardViewModel extends ChangeNotifier {
  final OrderService _orderService = OrderService();
  final ProductService _productService = ProductService();
  final CustomerService _customerService = CustomerService();

  int _totalSalesToday = 0;
  double _revenueToday = 0.0;
  int _lowStockProducts = 0;
  int _totalCustomers = 0;

  bool _isLoading = true;
  String? _error;

  int get totalSalesToday => _totalSalesToday;
  double get revenueToday => _revenueToday;
  int get lowStockProducts => _lowStockProducts;
  int get totalCustomers => _totalCustomers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DashboardViewModel() {
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Example: get today's orders (you can improve with date filter)
      // For simplicity, using total orders count as proxy
      final orders = await _orderService.getOrders().first; // get latest snapshot
      _totalSalesToday = orders.length;
      _revenueToday = orders.fold(0.0, (sum, order) => sum + order.total);

      // Low stock products
      final products = await _productService.getProducts().first;
      _lowStockProducts = products.where((p) => p.stockQty <= p.minStock).length;

      // Total customers
      final customers = await _customerService.getCustomers().first;
      _totalCustomers = customers.length;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load dashboard: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void refresh() {
    loadDashboardData();
  }
}