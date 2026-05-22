import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../core/constants/api_paths.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> createOrder(OrderModel order) async {
    try {
      final docRef = _firestore.collection(ApiPaths.orders).doc();

      final orderWithId = OrderModel(
        id:            docRef.id,
        cashierId:     order.cashierId,
        customerId:    order.customerId,
        items:         order.items,
        subtotal:      order.subtotal,
        total:         order.total,
        paymentMethod: order.paymentMethod,
        orderDate:     order.orderDate,
        status:        order.status,
      );

      debugPrint('📦 Saving order: ${orderWithId.toJson()}');
      await docRef.set(orderWithId.toJson());
      debugPrint('✅ Order saved with ID: ${docRef.id}');
      return docRef.id;
    } catch (e, stackTrace) {
      debugPrint('❌ createOrder error: $e');
      debugPrint('❌ stackTrace: $stackTrace');
      rethrow;
    }
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection(ApiPaths.orders)
        .where('customerId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => OrderModel.fromJson(doc.data()))
        .toList());
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _firestore
        .collection(ApiPaths.orders)
        .doc(orderId)
        .get();
    return doc.exists ? OrderModel.fromJson(doc.data()!) : null;
  }
}