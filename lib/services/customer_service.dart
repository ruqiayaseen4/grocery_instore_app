import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';

import '../models/customer_model.dart';

class CustomerService {
  final Firestore _firestore = Firestore.instance;
  final String _collection = 'customers';

  // Get all customers (firedart has no real-time streams → poll once)
  Stream<List<CustomerModel>> getCustomers() async* {
    try {
      final docs = await _firestore.collection(_collection).get();
      final customers = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return CustomerModel.fromJson(data);
      }).toList();
      yield customers;
    } catch (e) {
      debugPrint('Error fetching customers: $e');
      yield [];
    }
  }

  Future<String> addCustomer(CustomerModel customer) async {
    try {
      final doc = await _firestore.collection(_collection).add(customer.toJson());
      return doc.id;
    } catch (e) {
      debugPrint('Error adding customer: $e');
      rethrow;
    }
  }

  Future<void> updateCustomer(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(_collection).document(id).update(data);
    } catch (e) {
      debugPrint('Error updating customer: $e');
      rethrow;
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      await _firestore.collection(_collection).document(id).delete();
    } catch (e) {
      debugPrint('Error deleting customer: $e');
      rethrow;
    }
  }

  Future<CustomerModel?> getCustomerByPhone(String phone) async {
    try {
      final docs = await _firestore
          .collection(_collection)
          .where('phone', isEqualTo: phone)
          .get();

      if (docs.isEmpty) return null;

      final doc = docs.first;
      final data = Map<String, dynamic>.from(doc.map);
      data['id'] = doc.id;
      return CustomerModel.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching customer by phone: $e');
      return null;
    }
  }
}