// supplier_service.dart

import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';

import '../models/supplier_model.dart';

class SupplierService {
  final Firestore _firestore = Firestore.instance;

  static const String _suppliersCol     = 'suppliers';
  static const String _purchaseOrderCol = 'purchase_orders';
  static const String _productsCol      = 'products';

  // ═══════════════════════════════════════════════════════════
  //  SUPPLIERS
  // ═══════════════════════════════════════════════════════════

  Stream<List<SupplierModel>> get suppliersStream async* {
    try {
      final docs = await _firestore.collection(_suppliersCol).get();
      final suppliers = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return SupplierModel.fromJson(data);
      }).toList();
      suppliers.sort((a, b) => a.name.compareTo(b.name));
      yield suppliers;
    } catch (e) {
      debugPrint('suppliersStream error: $e');
      yield [];
    }
  }

  Future<List<SupplierModel>> getAll() async {
    try {
      final docs = await _firestore.collection(_suppliersCol).get();
      final suppliers = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return SupplierModel.fromJson(data);
      }).toList();
      suppliers.sort((a, b) => a.name.compareTo(b.name));
      return suppliers;
    } catch (e) {
      debugPrint('getAll suppliers error: $e');
      return [];
    }
  }

  Future<String> addSupplier(SupplierModel supplier) async {
    try {
      final doc = await _firestore
          .collection(_suppliersCol)
          .add(supplier.toJson());
      return doc.id;
    } catch (e) {
      debugPrint('addSupplier error: $e');
      rethrow;
    }
  }

  Future<void> updateSupplier(String id, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = DateTime.now().toIso8601String();
      await _firestore.collection(_suppliersCol).document(id).update(data);
    } catch (e) {
      debugPrint('updateSupplier error: $e');
      rethrow;
    }
  }

  Future<void> deleteSupplier(String id) async {
    try {
      await _firestore.collection(_suppliersCol).document(id).delete();
    } catch (e) {
      debugPrint('deleteSupplier error: $e');
      rethrow;
    }
  }

  Future<SupplierModel?> getSupplierById(String id) async {
    try {
      final doc =
      await _firestore.collection(_suppliersCol).document(id).get();
      final data = Map<String, dynamic>.from(doc.map);
      data['id'] = doc.id;
      return SupplierModel.fromJson(data);
    } catch (e) {
      debugPrint('getSupplierById error: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  PURCHASE ORDERS
  // ═══════════════════════════════════════════════════════════

  /// Create a new purchase order
  Future<String> createPurchaseOrder(PurchaseOrderModel order) async {
    try {
      final doc = await _firestore
          .collection(_purchaseOrderCol)
          .add(order.toJson());
      return doc.id;
    } catch (e) {
      debugPrint('createPurchaseOrder error: $e');
      rethrow;
    }
  }

  /// Get all purchase orders sorted by date descending
  Future<List<PurchaseOrderModel>> getPurchaseOrders() async {
    try {
      final docs =
      await _firestore.collection(_purchaseOrderCol).get();
      final orders = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return PurchaseOrderModel.fromJson(data);
      }).toList();
      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      return orders;
    } catch (e) {
      debugPrint('getPurchaseOrders error: $e');
      return [];
    }
  }

  /// Get purchase orders for a specific supplier
  Future<List<PurchaseOrderModel>> getPurchaseOrdersBySupplier(
      String supplierId) async {
    try {
      final docs = await _firestore
          .collection(_purchaseOrderCol)
          .where('supplierId', isEqualTo: supplierId)
          .get();
      final orders = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return PurchaseOrderModel.fromJson(data);
      }).toList();
      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      return orders;
    } catch (e) {
      debugPrint('getPurchaseOrdersBySupplier error: $e');
      return [];
    }
  }

  /// Update purchase order status
  Future<void> updatePurchaseOrderStatus(
      String orderId, String newStatus) async {
    try {
      final updateData = <String, dynamic>{
        'status': newStatus,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      if (newStatus == 'received') {
        updateData['receivedDate'] = DateTime.now().toIso8601String();
      }
      await _firestore
          .collection(_purchaseOrderCol)
          .document(orderId)
          .update(updateData);
    } catch (e) {
      debugPrint('updatePurchaseOrderStatus error: $e');
      rethrow;
    }
  }

  /// Confirm delivery — updates stock quantities in products collection
  /// and marks purchase order as received
  Future<void> confirmDelivery(PurchaseOrderModel order) async {
    try {
      // 1. Update each product's stock
      for (final item in order.items) {
        if (item.productId.isEmpty) continue;
        final productDoc = await _firestore
            .collection(_productsCol)
            .document(item.productId)
            .get();

        final currentStock =
            (productDoc['stockQty'] as num?)?.toInt() ?? 0;
        final newStock = currentStock + item.quantity;

        await _firestore
            .collection(_productsCol)
            .document(item.productId)
            .update({'stockQty': newStock});

        debugPrint(
            '✅ Restocked ${item.productName}: $currentStock → $newStock');
      }

      // 2. Mark purchase order as received
      await updatePurchaseOrderStatus(order.id, 'received');

      // 3. Update supplier lastOrderDate
      await _firestore
          .collection(_suppliersCol)
          .document(order.supplierId)
          .update({
        'lastOrderDate': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      debugPrint('✅ Delivery confirmed for order: ${order.id}');
    } catch (e) {
      debugPrint('confirmDelivery error: $e');
      rethrow;
    }
  }

  /// Cancel a purchase order
  Future<void> cancelPurchaseOrder(String orderId) async {
    try {
      await _firestore
          .collection(_purchaseOrderCol)
          .document(orderId)
          .update({
        'status': 'cancelled',
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('cancelPurchaseOrder error: $e');
      rethrow;
    }
  }
}