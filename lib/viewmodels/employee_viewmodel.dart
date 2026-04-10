import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../services/employee_service.dart';

class EmployeeViewModel extends ChangeNotifier {
  final EmployeeService _employeeService = EmployeeService();

  List<EmployeeModel> _employees = [];
  List<EmployeeModel> get employees => _employees;

  bool _isLoading = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  EmployeeViewModel() {
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final employeesStream = _employeeService.getEmployees();
      _employees = await employeesStream.first;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load employees: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEmployee(EmployeeModel employee) async {
    try {
      await _employeeService.addEmployee(employee);
      loadEmployees(); // refresh list
    } catch (e) {
      _errorMessage = 'Failed to add employee: $e';
      notifyListeners();
    }
  }

  Future<void> updateEmployee(String id, Map<String, dynamic> data) async {
    try {
      await _employeeService.updateEmployee(id, data);
      loadEmployees();
    } catch (e) {
      _errorMessage = 'Update failed: $e';
      notifyListeners();
    }
  }

  Future<void> deleteEmployee(String id) async {
    try {
      await _employeeService.deleteEmployee(id);
      loadEmployees();
    } catch (e) {
      _errorMessage = 'Delete failed: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
