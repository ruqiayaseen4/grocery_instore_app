import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../services/customer_service.dart';

class CustomerViewModel extends ChangeNotifier {
  final CustomerService _customerService = CustomerService();

  List<CustomerModel> _customers = [];
  List<CustomerModel> get customers => _customers;

  bool _isLoading = true;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  CustomerViewModel() {
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _customers = await _customerService.getCustomers().first;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load customers: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCustomer(CustomerModel customer) async {
    try {
      await _customerService.addCustomer(customer);
      loadCustomers(); // refresh list
    } catch (e) {
      _error = 'Failed to add customer: $e';
      notifyListeners();
    }
  }

  Future<void> updateCustomer(String id, Map<String, dynamic> data) async {
    try {
      await _customerService.updateCustomer(id, data);
      loadCustomers();
    } catch (e) {
      _error = 'Update failed: $e';
      notifyListeners();
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      await _customerService.deleteCustomer(id);
      loadCustomers();
    } catch (e) {
      _error = 'Delete failed: $e';
      notifyListeners();
    }
  }
}