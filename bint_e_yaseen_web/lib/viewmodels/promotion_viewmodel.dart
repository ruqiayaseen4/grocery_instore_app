import 'package:flutter/material.dart';
import '../models/promotion_model.dart';
import '../repositories/promotion_repository.dart';

class PromotionViewModel extends ChangeNotifier {
  final PromotionRepository _repository = PromotionRepository();

  List<PromotionModel> _promotions = [];
  bool _isLoading = false;

  List<PromotionModel> get promotions => _promotions;
  bool get isLoading => _isLoading;

  void loadPromotions() {
    _isLoading = true;
    notifyListeners();

    _repository.getActivePromotions().listen((list) {
      _promotions = list;
      _isLoading = false;
      notifyListeners();
    });
  }
}