import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';
import '../models/employee_model.dart';

class EmployeeService {
  final Firestore _firestore = Firestore.instance;
  final String _collection = 'employees';

  Stream<List<EmployeeModel>> getEmployees() async* {
    try {
      final docs = await _firestore.collection(_collection).get();
      final employees = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return EmployeeModel.fromJson(data);
      }).toList();
      yield employees;
    } catch (e) {
      debugPrint('Error fetching employees: $e');
      yield [];
    }
  }

  Future<void> addEmployee(EmployeeModel employee) async {
    try {
      await _firestore.collection(_collection).add(employee.toJson());
    } catch (e) {
      debugPrint('Error adding employee: $e');
      rethrow;
    }
  }

  Future<void> updateEmployee(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(_collection).document(id).update(data);
    } catch (e) {
      debugPrint('Error updating employee: $e');
      rethrow;
    }
  }

  Future<void> deleteEmployee(String id) async {
    try {
      await _firestore.collection(_collection).document(id).delete();
    } catch (e) {
      debugPrint('Error deleting employee: $e');
      rethrow;
    }
  }
}