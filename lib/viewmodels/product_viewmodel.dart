import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  ProductModel? _selectedProduct;
  ProductModel? get selectedProduct => _selectedProduct;

  bool _isLoading = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ProductViewModel() {
    loadProducts();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final productsStream = _productService.getProducts();
      _products = await productsStream.first;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load products: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      await _productService.addProduct(product);
      loadProducts();
    } catch (e) {
      _errorMessage = 'Failed to add product: $e';
      notifyListeners();
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      await _productService.updateProduct(id, data);
      loadProducts();
    } catch (e) {
      _errorMessage = 'Update failed: $e';
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _productService.deleteProduct(id);
      loadProducts();
    } catch (e) {
      _errorMessage = 'Delete failed: $e';
      notifyListeners();
    }
  }

  Future<void> selectProduct(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final product = await _productService.getProductById(id);
      _selectedProduct = product;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load product details: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSelectedProduct() {
    _selectedProduct = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}