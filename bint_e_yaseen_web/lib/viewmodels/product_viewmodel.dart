import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _repository = ProductRepository();

  List<ProductModel> _products = [];

  bool _isLoading = false;
  String? _errorMessage;

  // ── Active filters ───────────────────────────────────────────────────
  String _selectedCategory = 'All';
  String _searchQuery = '';
  double _maxPrice = 10000;
  double _currentMaxPrice = 10000;

  // ── Getters ──────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  double get maxPrice => _maxPrice;
  double get currentMaxPrice => _currentMaxPrice;

  List<ProductModel> get products {
    return _products.where((p) {
      final matchesCategory = _selectedCategory == 'All' ||
          (p.category?.toLowerCase() == _selectedCategory.toLowerCase());
      final matchesSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesPrice = p.price <= _currentMaxPrice;
      return matchesCategory && matchesSearch && matchesPrice;
    }).toList();
  }

  /// Load all products via real-time stream
  void loadProducts() {
    _setLoading(true);
    _repository.getAllProducts().listen(
          (productList) {
        _products = productList;
        // Set max price from data
        if (productList.isNotEmpty) {
          _maxPrice =
              productList.map((p) => p.price).reduce((a, b) => a > b ? a : b);
          _currentMaxPrice = _maxPrice;
        }
        _setLoading(false);
      },
      onError: (error) {
        _errorMessage = error.toString();
        _setLoading(false);
      },
    );
  }

  void searchProducts(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setPriceRange(double max) {
    _currentMaxPrice = max;
    notifyListeners();
  }

  void clearFilter() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _currentMaxPrice = _maxPrice;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}