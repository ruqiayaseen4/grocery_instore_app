import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../repositories/cart_repository.dart';

class CartViewModel extends ChangeNotifier {
  final CartRepository _repository = CartRepository();

  CartModel? _cart;
  bool _isLoading = false;
  String? _errorMessage;

  CartModel? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _cart == null || _cart!.items.isEmpty;
  int get itemCount => _cart?.itemCount ?? 0;
  double get total => _cart?.total ?? 0.0;
  double get subtotal => _cart?.subtotal ?? 0.0;

  // ── Load user's cart (real-time) ────────────────────────────────────────
  void loadCart(String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      _cart = null;
      notifyListeners();
      return;
    }

    _setLoading(true);
    _repository.getUserCart(userId).listen(
          (cartData) {
        _cart = cartData;
        _setLoading(false);
      },
      onError: (e) {
        _errorMessage = e.toString();
        _setLoading(false);
      },
    );
  }

  // ── Add item to cart ────────────────────────────────────────────────────
  Future<void> addToCart(CartItem item, String? userId) async {
    if (userId == null || userId.trim().isEmpty) return;
    try {
      await _repository.addToCart(userId, item);
      // Stream will auto-update _cart via loadCart listener
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ── Remove single item ──────────────────────────────────────────────────
  Future<void> removeItem(String productId, String userId) async {
    try {
      await _repository.removeItem(userId, productId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ── Update quantity of an item ──────────────────────────────────────────
  Future<void> updateQuantity(
      String productId, int newQty, String userId) async {
    if (_cart == null) return;

    final updatedItems = _cart!.items.map((item) {
      if (item.productId == productId) {
        return CartItem(
          productId: item.productId,
          name: item.name,
          price: item.price,
          quantity: newQty,
          imageUrl: item.imageUrl,
          category: item.category,
        );
      }
      return item;
    }).where((item) => item.quantity > 0).toList();

    final subtotal = updatedItems.fold<double>(
        0, (sum, item) => sum + (item.price * item.quantity));
    final itemCount =
    updatedItems.fold<int>(0, (sum, item) => sum + item.quantity);

    final newCart = CartModel(
      userId: userId,
      items: updatedItems,
      subtotal: subtotal,
      total: subtotal,
      itemCount: itemCount,
    );

    try {
      await _repository.updateCart(newCart);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ── Update entire cart ──────────────────────────────────────────────────
  Future<void> updateCart(CartModel newCart) async {
    try {
      await _repository.updateCart(newCart);
      _cart = newCart;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ── Clear cart ──────────────────────────────────────────────────────────
  Future<void> clearCart() async {
    if (_cart != null) {
      try {
        await _repository.clearCart(_cart!.userId);
        _cart = null;
        notifyListeners();
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
      }
    }
  }

  Future<void> clearCartByUserId(String userId) async {
    try {
      await _repository.clearCart(userId);
      _cart = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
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