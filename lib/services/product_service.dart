import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';

import '../models/product_model.dart';

class ProductService {
  final Firestore _firestore = Firestore.instance;
  final String _collection = 'products';

  // firedart has no real-time snapshots → use async* stream
  Stream<List<ProductModel>> getProducts() async* {
    try {
      final docs = await _firestore.collection(_collection).get();
      final products = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return ProductModel.fromJson(data);
      }).toList();
      yield products;
    } catch (e) {
      debugPrint('Error fetching products: $e');
      yield [];
    }
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).document(id).get();
      final data = Map<String, dynamic>.from(doc.map);
      data['id'] = doc.id;
      return ProductModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching product: $e');
      return null;
    }
  }

  Future<ProductModel?> getProductByBarcode(String barcode) async {
    try {
      final docs = await _firestore
          .collection(_collection)
          .where('barcode', isEqualTo: barcode)
          .get();

      if (docs.isEmpty) return null;

      final doc = docs.first;
      final data = Map<String, dynamic>.from(doc.map);
      data['id'] = doc.id;
      return ProductModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching product by barcode: $e');
      return null;
    }
  }

  Future<String> addProduct(ProductModel product) async {
    try {
      final doc = await _firestore.collection(_collection).add(product.toJson());
      return doc.id;
    } catch (e) {
      debugPrint('Error adding product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(_collection).document(id).update(data);
    } catch (e) {
      debugPrint('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _firestore.collection(_collection).document(id).delete();
    } catch (e) {
      debugPrint('Error deleting product: $e');
      rethrow;
    }
  }

  // firedart has no FieldValue.increment → fetch current value and update manually
  Future<void> updateStock(String productId, int change) async {
    try {
      final doc = await _firestore
          .collection(_collection)
          .document(productId)
          .get();

      final currentQty = (doc.map['stockQty'] as num?)?.toInt() ?? 0;
      final newQty = currentQty + change;

      await _firestore.collection(_collection).document(productId).update({
        'stockQty': newQty,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error updating stock: $e');
      rethrow;
    }
  }
}