import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../core/constants/api_paths.dart';

class CategoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<CategoryModel>> getAllCategories() {
    return _firestore
        .collection(ApiPaths.categories)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return CategoryModel.fromJson(data);
    }).toList());
  }

  Future<void> addCategory(CategoryModel category) async {
    await _firestore
        .collection(ApiPaths.categories)
        .doc(category.id)
        .set(category.toJson());
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _firestore
        .collection(ApiPaths.categories)
        .doc(category.id)
        .update(category.toJson());
  }

  Future<void> deleteCategory(String id) async {
    await _firestore.collection(ApiPaths.categories).doc(id).delete();
  }
}