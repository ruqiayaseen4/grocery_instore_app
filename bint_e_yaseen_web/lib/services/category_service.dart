import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../core/constants/api_paths.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<CategoryModel>> getAllCategories() {
    return _firestore
        .collection(ApiPaths.categories)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => CategoryModel.fromJson(doc.data())).toList());
  }

  Future<void> addCategory(CategoryModel category) async {
    await _firestore.collection(ApiPaths.categories).doc(category.id).set(category.toJson());
  }
}