import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';

import '../models/order_model.dart';

class OrderService {
  final Firestore _firestore = Firestore.instance;
  final String _collection = 'orders';

  Future<String> createOrder(OrderModel order) async {
    try {
      final doc = await _firestore.collection(_collection).add(order.toJson());
      return doc.id;
    } catch (e) {
      debugPrint('Error creating order: $e');
      rethrow;
    }
  }

  Stream<List<OrderModel>> getOrders() async* {
    try {
      final docs = await _firestore.collection(_collection).get();
      final orders = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return OrderModel.fromJson(data);
      }).toList();

      // Sort by orderDate descending
      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      yield orders;
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      yield [];
    }
  }

  Stream<List<OrderModel>> getOrdersByCashier(String cashierId) async* {
    try {
      final docs = await _firestore
          .collection(_collection)
          .where('cashierId', isEqualTo: cashierId)
          .get();

      final orders = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return OrderModel.fromJson(data);
      }).toList();

      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      yield orders;
    } catch (e) {
      debugPrint('Error fetching orders by cashier: $e');
      yield [];
    }
  }

  Future<OrderModel?> getOrderById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).document(id).get();
      final data = Map<String, dynamic>.from(doc.map);
      data['id'] = doc.id;
      return OrderModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching order: $e');
      return null;
    }
  }
}