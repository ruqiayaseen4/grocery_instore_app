import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/promotion_model.dart';
import '../core/constants/api_paths.dart';

class PromotionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<PromotionModel>> getActivePromotions() {
    return _firestore
        .collection(ApiPaths.promotions)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => PromotionModel.fromJson(doc.data())).toList());
  }

  Future<void> addPromotion(PromotionModel promotion) async {
    await _firestore.collection(ApiPaths.promotions).doc(promotion.id).set(promotion.toJson());
  }
}