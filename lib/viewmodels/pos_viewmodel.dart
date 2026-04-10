import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';

class POSViewModel extends ChangeNotifier {
  final ProductService _productService = ProductService();
  final OrderService _orderService = OrderService();

  // Cart: product + quantity
  final List<CartItem> _cart = [];
  List<CartItem> get cart => _cart;

  double get subtotal => _cart.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  double get total => subtotal; // add tax/discount later if needed

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Add product to cart by barcode scan / search
  Future<void> addToCart(String barcode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final product = await _productService.getProductByBarcode(barcode);
      if (product == null) {
        _errorMessage = 'Product not found';
        notifyListeners();
        return;
      }

      if (product.stockQty <= 0) {
        _errorMessage = 'Out of stock';
        notifyListeners();
        return;
      }

      // Check if already in cart
      final existingIndex = _cart.indexWhere((item) => item.product.id == product.id);
      if (existingIndex != -1) {
        // Increase quantity if stock allows
        if (_cart[existingIndex].quantity < product.stockQty) {
          _cart[existingIndex].quantity++;
        } else {
          _errorMessage = 'Not enough stock';
        }
      } else {
        // Add new item
        _cart.add(CartItem(product: product, quantity: 1));
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void increaseQuantity(String productId) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index != -1 && _cart[index].quantity < _cart[index].product.stockQty) {
      _cart[index].quantity++;
      notifyListeners();
    }
  }

  void decreaseQuantity(String productId) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (_cart[index].quantity > 1) {
        _cart[index].quantity--;
      } else {
        _cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  Future<bool> placeOrder(String cashierId, {String? customerId}) async {
    if (_cart.isEmpty) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final orderItems = _cart.map((item) => OrderItem(
        productId: item.product.id,
        name: item.product.name,
        price: item.product.price,
        quantity: item.quantity,
      )).toList();

      final order = OrderModel(
        id: '',
        cashierId: cashierId,
        customerId: customerId,
        items: orderItems,
        subtotal: subtotal,
        total: total,
        paymentMethod: 'cash', // can be dynamic later
        orderDate: DateTime.now(),
        status: 'completed',
      );

      final orderId = await _orderService.createOrder(order);

      // Update stock for each product
      for (var item in _cart) {
        await _productService.updateStock(item.product.id, -item.quantity);
      }

      _cart.clear();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Order failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}

// Helper class for cart (product + quantity)
class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}