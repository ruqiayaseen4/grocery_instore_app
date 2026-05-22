import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_model.dart';
import '../core/constants/api_paths.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<CartModel?> getUserCart(String userId) {
    return _firestore
        .collection('carts')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? CartModel.fromJson(doc.data()!) : null);
  }

  Future<void> updateCart(CartModel cart) async {
    await _firestore.collection('carts').doc(cart.userId).set(cart.toJson());
  }

  Future<void> clearCart(String userId) async {
    await _firestore.collection('carts').doc(userId).delete();
  }
}