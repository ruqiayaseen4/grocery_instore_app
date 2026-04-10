import 'package:firedart/firedart.dart';
import '../models/promotion_model.dart';

class PromotionService {
  final Firestore _firestore = Firestore.instance;

  Map<String, dynamic> _toFirestore(PromotionModel p) => {
    'name': p.name,
    'description': p.description,
    'discountType': p.discountType,
    'discountRate': p.discountRate,
    'discountText': p.discountText,
    'productIds': p.productIds,
    'applyToAll': p.applyToAll,
    'isAutoExpiry': p.isAutoExpiry,
    'startDate': p.startDate?.toIso8601String(),
    'endDate': p.endDate?.toIso8601String(),
    'isActive': p.isActive,
    'createdAt': p.createdAt?.toIso8601String() ??
        DateTime.now().toIso8601String(),
    'updatedAt': DateTime.now().toIso8601String(),
  };

  PromotionModel _fromDoc(Document doc) {
    final data = {'id': doc.id, ...Map<String, dynamic>.from(doc.map)};
    return PromotionModel.fromJson(data);
  }

  /// Fetch all promotions once
  Future<List<PromotionModel>> fetchAll() async {
    final docs = await _firestore.collection('promotions').get();
    return docs.map(_fromDoc).toList();
  }

  /// Stream of active promotions (polled via fetch)
  Stream<List<PromotionModel>> getActivePromotions() async* {
    yield await fetchAll();
  }

  Future<void> addPromotion(PromotionModel promotion) async {
    await _firestore
        .collection('promotions')
        .add(_toFirestore(promotion));
  }

  Future<void> updatePromotion(
      String id, Map<String, dynamic> data) async {
    await _firestore
        .collection('promotions')
        .document(id)
        .update({...data, 'updatedAt': DateTime.now().toIso8601String()});
  }

  Future<void> deletePromotion(String id) async {
    await _firestore.collection('promotions').document(id).delete();
  }

  /// Auto-create expiry promotion for a product
  Future<void> createExpiryPromotion({
    required String productId,
    required String productName,
    required double discountRate,
    required DateTime expiryDate,
  }) async {
    final now = DateTime.now();
    final data = {
      'name': 'Expiry Discount – $productName',
      'description':
      'Auto-applied discount for product nearing expiry.',
      'discountType': 'percentage',
      'discountRate': discountRate,
      'discountText': '',
      'productIds': [productId],
      'applyToAll': false,
      'isAutoExpiry': true,
      'startDate': now.toIso8601String(),
      'endDate': expiryDate.toIso8601String(),
      'isActive': true,
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
    };
    await _firestore.collection('promotions').add(data);
  }
}