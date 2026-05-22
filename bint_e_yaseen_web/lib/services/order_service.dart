import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../core/constants/api_paths.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> createOrder(OrderModel order) async {
    final docRef = await _firestore.collection(ApiPaths.orders).add(order.toJson());
    return docRef.id;
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection(ApiPaths.orders)
        .where('customerId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => OrderModel.fromJson(doc.data())).toList());
  }
}