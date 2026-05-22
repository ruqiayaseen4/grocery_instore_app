import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class OrderViewModel extends ChangeNotifier {
  final OrderRepository _repository = OrderRepository();

  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  void loadUserOrders(String userId) {
    _isLoading = true;
    notifyListeners();

    _repository.getUserOrders(userId).listen((list) {
      _orders = list;
      _isLoading = false;
      notifyListeners();
    });
  }
}