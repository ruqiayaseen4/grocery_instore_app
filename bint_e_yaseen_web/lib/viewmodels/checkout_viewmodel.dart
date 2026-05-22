import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class CheckoutViewModel extends ChangeNotifier {
  final OrderRepository _orderRepo = OrderRepository();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<String?> placeOrder(OrderModel order) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String orderId = await _orderRepo.createOrder(order);
      _isLoading = false;
      notifyListeners();
      return orderId;
    } catch (e, stackTrace) {
      debugPrint('❌ placeOrder error: $e');
      debugPrint('❌ stackTrace: $stackTrace');
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}