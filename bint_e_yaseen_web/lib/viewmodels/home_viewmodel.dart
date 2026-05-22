import 'package:flutter/material.dart';
import '../repositories/product_repository.dart';
import '../repositories/category_repository.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class HomeViewModel extends ChangeNotifier {
  final ProductRepository _productRepo = ProductRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();

  List<ProductModel> _allProducts = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  // Featured grid still shows only 8
  List<ProductModel> get featuredProducts =>
      _allProducts.take(8).toList();

  // Expiry section gets ALL products so none are missed
  List<ProductModel> get allProductsForExpiry => _allProducts;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  void loadHomeData() {
    _isLoading = true;
    notifyListeners();

    _productRepo.getAllProducts().listen((products) {
      _allProducts = products;
      notifyListeners();
    });

    _categoryRepo.getAllCategories().listen((cats) {
      _categories = cats;
      _isLoading = false;
      notifyListeners();
    });
  }
}