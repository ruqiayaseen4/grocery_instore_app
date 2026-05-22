import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../core/constants/api_paths.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Real-time stream of all products
  Stream<List<ProductModel>> getAllProducts() {
    return _firestore
        .collection(ApiPaths.products)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ProductModel.fromJson(data);
    }).toList());
  }

  // Get single product by ID
  Future<ProductModel?> getProductById(String id) async {
    final doc =
    await _firestore.collection(ApiPaths.products).doc(id).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = doc.id;
      return ProductModel.fromJson(data);
    }
    return null;
  }

  // Add new product
  Future<void> addProduct(ProductModel product) async {
    await _firestore
        .collection(ApiPaths.products)
        .doc(product.id)
        .set(product.toJson());
  }

  // Update product
  Future<void> updateProduct(ProductModel product) async {
    await _firestore
        .collection(ApiPaths.products)
        .doc(product.id)
        .update(product.toJson());
  }

  // Delete product
  Future<void> deleteProduct(String id) async {
    await _firestore.collection(ApiPaths.products).doc(id).delete();
  }

  // Search products by name
  Future<List<ProductModel>> searchProducts(String query) async {
    final snapshot = await _firestore
        .collection(ApiPaths.products)
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '$query\uf8ff')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ProductModel.fromJson(data);
    }).toList();
  }

  // Get low stock products (real-time stream)
  Stream<List<ProductModel>> getLowStockProducts() {
    return _firestore
        .collection(ApiPaths.products)
        .where('stockQty', isLessThanOrEqualTo: 10)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ProductModel.fromJson(data);
    }).toList());
  }
}