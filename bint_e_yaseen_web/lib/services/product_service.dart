import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../core/constants/api_paths.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Real-time stream of all products
  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection(ApiPaths.products)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id; // ✅ inject document ID
      return ProductModel.fromJson(data);
    }).toList());
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc =
    await _firestore.collection(ApiPaths.products).doc(id).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = doc.id; // ✅ inject document ID
      return ProductModel.fromJson(data);
    }
    return null;
  }

  Future<void> addProduct(ProductModel product) async {
    await _firestore
        .collection(ApiPaths.products)
        .doc(product.id)
        .set(product.toJson());
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _firestore.collection(ApiPaths.products).doc(id).update(data);
  }

  Future<void> deleteProduct(String id) async {
    await _firestore.collection(ApiPaths.products).doc(id).delete();
  }

  Future<void> updateStock(String productId, int change) async {
    await _firestore.collection(ApiPaths.products).doc(productId).update({
      'stockQty': FieldValue.increment(change),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}