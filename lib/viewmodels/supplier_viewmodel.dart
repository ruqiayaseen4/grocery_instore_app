// supplier_viewmodel.dart

import 'package:flutter/material.dart';
import '../models/supplier_model.dart';
import '../services/supplier_service.dart';

class SupplierViewModel extends ChangeNotifier {
  final SupplierService _supplierService = SupplierService();

  // ── Suppliers ──────────────────────────────────────────────
  List<SupplierModel> _suppliers = [];
  List<SupplierModel> get suppliers => _suppliers;

  // ── Purchase Orders ────────────────────────────────────────
  List<PurchaseOrderModel> _purchaseOrders = [];
  List<PurchaseOrderModel> get purchaseOrders => _purchaseOrders;

  // ── State ──────────────────────────────────────────────────
  bool _isLoading = false;
  String? _errorMessage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ── Stats ──────────────────────────────────────────────────
  int get totalSuppliers  => _suppliers.length;
  int get activeSuppliers =>
      _suppliers.where((s) => s.status == 'active').length;
  int get pendingSuppliers =>
      _suppliers.where((s) => s.status == 'pending').length;

  int get pendingOrders =>
      _purchaseOrders.where((o) => o.status == 'pending').length;
  int get receivedOrders =>
      _purchaseOrders.where((o) => o.status == 'received').length;

  SupplierViewModel() {
    loadAll();
  }

  // ═══════════════════════════════════════════════════════════
  //  LOAD
  // ═══════════════════════════════════════════════════════════

  Future<void> loadAll() async {
    await Future.wait([loadSuppliers(), loadPurchaseOrders()]);
  }

  Future<void> loadSuppliers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _suppliers = await _supplierService.suppliersStream.first;
    } catch (e) {
      _errorMessage = 'Failed to load suppliers: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPurchaseOrders() async {
    try {
      _purchaseOrders = await _supplierService.getPurchaseOrders();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load purchase orders: $e';
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  SUPPLIER CRUD
  // ═══════════════════════════════════════════════════════════

  Future<bool> addSupplier(SupplierModel supplier) async {
    try {
      await _supplierService.addSupplier(supplier);
      await loadSuppliers();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add supplier: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSupplier(
      String id, Map<String, dynamic> data) async {
    try {
      await _supplierService.updateSupplier(id, data);
      await loadSuppliers();
      return true;
    } catch (e) {
      _errorMessage = 'Update failed: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSupplier(String id) async {
    try {
      await _supplierService.deleteSupplier(id);
      await loadSuppliers();
      return true;
    } catch (e) {
      _errorMessage = 'Delete failed: $e';
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  PURCHASE ORDERS
  // ═══════════════════════════════════════════════════════════

  Future<bool> createPurchaseOrder(PurchaseOrderModel order) async {
    try {
      await _supplierService.createPurchaseOrder(order);
      await loadPurchaseOrders();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create purchase order: $e';
      notifyListeners();
      return false;
    }
  }

  /// Confirm delivery → restocks all products automatically
  Future<bool> confirmDelivery(PurchaseOrderModel order) async {
    try {
      await _supplierService.confirmDelivery(order);
      await Future.wait([loadSuppliers(), loadPurchaseOrders()]);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to confirm delivery: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelPurchaseOrder(String orderId) async {
    try {
      await _supplierService.cancelPurchaseOrder(orderId);
      await loadPurchaseOrders();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to cancel order: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOrderStatus(
      String orderId, String newStatus) async {
    try {
      await _supplierService.updatePurchaseOrderStatus(
          orderId, newStatus);
      await loadPurchaseOrders();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update status: $e';
      notifyListeners();
      return false;
    }
  }

  /// Get purchase orders for a specific supplier
  List<PurchaseOrderModel> getOrdersForSupplier(String supplierId) {
    return _purchaseOrders
        .where((o) => o.supplierId == supplierId)
        .toList();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}