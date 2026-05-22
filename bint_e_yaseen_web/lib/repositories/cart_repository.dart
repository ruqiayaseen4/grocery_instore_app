import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_model.dart';

class CartRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Get user's cart (real-time stream) ─────────────────────────────────
  Stream<CartModel?> getUserCart(String userId) {
    return _firestore
        .collection('carts')
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return CartModel.fromJson(doc.data()!);
    });
  }

  // ── Add item to cart ────────────────────────────────────────────────────
  // Instead of arrayUnion (which causes duplicates & no total recalc),
  // we read the current cart, merge the item, recalculate totals, then save.
  Future<void> addToCart(String userId, CartItem newItem) async {
    final docRef = _firestore.collection('carts').doc(userId);
    final doc = await docRef.get();

    List<CartItem> currentItems = [];

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      final rawItems = data['items'] as List<dynamic>? ?? [];
      currentItems = rawItems
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    // Check if item already exists → increase quantity
    final existingIndex = currentItems
        .indexWhere((item) => item.productId == newItem.productId);

    if (existingIndex >= 0) {
      final existing = currentItems[existingIndex];
      currentItems[existingIndex] = CartItem(
        productId: existing.productId,
        name: existing.name,
        price: existing.price,
        quantity: existing.quantity + newItem.quantity,
        imageUrl: existing.imageUrl,
        category: existing.category,
      );
    } else {
      currentItems.add(newItem);
    }

    // Recalculate totals
    final subtotal = currentItems.fold<double>(
        0, (sum, item) => sum + (item.price * item.quantity));
    final itemCount =
    currentItems.fold<int>(0, (sum, item) => sum + item.quantity);

    // Save full cart to Firestore
    await docRef.set({
      'userId': userId,
      'items': currentItems.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'total': subtotal, // Add delivery logic here if needed
      'itemCount': itemCount,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  // ── Update entire cart ──────────────────────────────────────────────────
  Future<void> updateCart(CartModel cart) async {
    final subtotal = cart.items.fold<double>(
        0, (sum, item) => sum + (item.price * item.quantity));
    final itemCount =
    cart.items.fold<int>(0, (sum, item) => sum + item.quantity);

    await _firestore.collection('carts').doc(cart.userId).set({
      'userId': cart.userId,
      'items': cart.items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'total': subtotal,
      'itemCount': itemCount,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  // ── Remove single item from cart ────────────────────────────────────────
  Future<void> removeItem(String userId, String productId) async {
    final docRef = _firestore.collection('carts').doc(userId);
    final doc = await docRef.get();

    if (!doc.exists || doc.data() == null) return;

    final data = doc.data()!;
    final rawItems = data['items'] as List<dynamic>? ?? [];
    List<CartItem> items = rawItems
        .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    items.removeWhere((item) => item.productId == productId);

    final subtotal =
    items.fold<double>(0, (sum, item) => sum + (item.price * item.quantity));
    final itemCount =
    items.fold<int>(0, (sum, item) => sum + item.quantity);

    await docRef.set({
      'userId': userId,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'total': subtotal,
      'itemCount': itemCount,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  // ── Clear cart ──────────────────────────────────────────────────────────
  Future<void> clearCart(String userId) async {
    await _firestore.collection('carts').doc(userId).delete();
  }
}