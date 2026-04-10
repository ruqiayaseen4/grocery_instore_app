import 'package:flutter/material.dart';
import '../models/promotion_model.dart';
import '../services/promotion_service.dart';

class PromotionViewModel extends ChangeNotifier {
  final PromotionService _service = PromotionService();

  List<PromotionModel> _promotions = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<PromotionModel> get promotions => _promotions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<PromotionModel> get activePromotions => _promotions
      .where((p) => p.isActive && p.isValid)
      .toList();

  List<PromotionModel> get upcomingPromotions => _promotions
      .where((p) =>
  p.startDate != null &&
      DateTime.now().isBefore(p.startDate!))
      .toList();

  PromotionViewModel() {
    loadPromotions();
  }

  Future<void> loadPromotions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _promotions = await _service.fetchAll();
    } catch (e) {
      _errorMessage = 'Failed to load promotions: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPromotion(PromotionModel promotion) async {
    try {
      await _service.addPromotion(promotion);
      await loadPromotions();
    } catch (e) {
      _errorMessage = 'Failed to add promotion: $e';
      notifyListeners();
    }
  }

  Future<void> updatePromotion(
      String id, Map<String, dynamic> data) async {
    try {
      await _service.updatePromotion(id, data);
      await loadPromotions();
    } catch (e) {
      _errorMessage = 'Update failed: $e';
      notifyListeners();
    }
  }

  Future<void> deletePromotion(String id) async {
    try {
      await _service.deletePromotion(id);
      await loadPromotions();
    } catch (e) {
      _errorMessage = 'Delete failed: $e';
      notifyListeners();
    }
  }

  /// Call this from expiry card "Apply" button
  Future<void> createExpiryPromotion({
    required String productId,
    required String productName,
    required double discountRate,
    required DateTime expiryDate,
  }) async {
    try {
      await _service.createExpiryPromotion(
        productId: productId,
        productName: productName,
        discountRate: discountRate,
        expiryDate: expiryDate,
      );
      await loadPromotions();
    } catch (e) {
      _errorMessage = 'Failed to create expiry promotion: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}