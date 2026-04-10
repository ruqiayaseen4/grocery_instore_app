// lib/services/firebase_service.dart

import 'package:firedart/auth/firebase_auth.dart';
import 'package:firedart/auth/user_gateway.dart';
import 'package:firedart/firestore/firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/expiry_product_model.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final Firestore _firestore = Firestore.instance;

  static Firestore get firestore => _firestore;
  static FirebaseAuth get auth => _auth;
  static bool get isSignedIn => _auth.isSignedIn;

  static String? get currentUserId {
    try {
      return _auth.isSignedIn ? _auth.userId : null;
    } catch (_) {
      return null;
    }
  }

  static Future<User?> getCurrentUser() async {
    try {
      if (!_auth.isSignedIn) return null;
      return await _auth.getUser();
    } catch (e) {
      debugPrint('getCurrentUser failed: $e');
      return null;
    }
  }

  static Future<void> signOut() async {
    _auth.signOut();
  }

  // ─── Expiry Products ───────────────────────────────────────────────

  /// Fetch all products from the 'products' collection
  Future<List<ExpiryProductModel>> getExpiryProducts() async {
    try {
      final collection = await _firestore.collection('products').get();
      return collection.map((doc) => ExpiryProductModel.fromDocument(doc)).toList();
    } catch (e) {
      debugPrint('getExpiryProducts failed: $e');
      return [];
    }
  }

  /// Apply a discount field to a product document in Firestore
  Future<void> applyDiscount(String productId, double discountPercent) async {
    try {
      await _firestore.collection('products').document(productId).update({
        'discountPercent': discountPercent,
        'discountAppliedAt': DateTime.now().toIso8601String(),
        'discountReason': 'Near expiry – auto applied',
      });
      debugPrint('Discount $discountPercent% applied to $productId');
    } catch (e) {
      debugPrint('applyDiscount failed: $e');
      rethrow;
    }
  }

  /// Remove discount from a product (e.g. after it expires or is restocked)
  Future<void> removeDiscount(String productId) async {
    try {
      await _firestore.collection('products').document(productId).update({
        'discountPercent': 0,
        'discountAppliedAt': null,
        'discountReason': null,
      });
    } catch (e) {
      debugPrint('removeDiscount failed: $e');
      rethrow;
    }
  }
}