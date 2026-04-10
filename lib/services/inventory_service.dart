
import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';

import '../models/inventory_model.dart';

class InventoryService {
  final Firestore _firestore = Firestore.instance;
  final String _collection = 'inventory_logs';

  Future<void> logStockChange(InventoryLogModel log) async {
    try {
      await _firestore.collection(_collection).add(log.toJson());
    } catch (e) {
      debugPrint('Error logging inventory change: $e');
    }
  }

  // firedart has no real-time streams → async* stream
  Stream<List<InventoryLogModel>> getRecentLogs({int limit = 20}) async* {
    try {
      final docs = await _firestore.collection(_collection).get();
      final logs = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return InventoryLogModel.fromJson(data);
      }).toList();

      // Sort by timestamp descending and limit manually
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      yield logs.take(limit).toList();
    } catch (e) {
      debugPrint('Error fetching inventory logs: $e');
      yield [];
    }
  }

  Stream<List<InventoryLogModel>> getProductLogs(
      String productId, {
        int limit = 50,
      }) async* {
    try {
      final docs = await _firestore
          .collection(_collection)
          .where('productId', isEqualTo: productId)
          .get();

      final logs = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return InventoryLogModel.fromJson(data);
      }).toList();

      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      yield logs.take(limit).toList();
    } catch (e) {
      debugPrint('Error fetching product logs: $e');
      yield [];
    }
  }
}