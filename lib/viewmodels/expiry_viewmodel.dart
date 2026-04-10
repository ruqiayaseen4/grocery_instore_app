import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import '../models/expiry_product_model.dart';
import '../services/firebase_service.dart';
import 'dart:io';

class ExpiryViewModel extends ChangeNotifier {
  List<ExpiryProductModel> _allProducts = [];
  List<ExpiryProductModel> _filteredProducts = [];
  String _searchQuery = '';
  String _selectedTab = 'All Products';
  bool _isLoading = true;
  String? _errorMessage;
  final FirebaseService _firestoreService = FirebaseService();

  List<ExpiryProductModel> get filteredProducts => _filteredProducts;
  bool get isLoading => _isLoading;
  String get selectedTab => _selectedTab;
  String? get errorMessage => _errorMessage;

  List<String> get tabs => ['Expired', 'Today', 'This Week', 'Alert', 'All Products'];

  int get expiredCount  => _allProducts.where((p) => p.isExpired).length;
  int get todayCount    => _allProducts.where((p) => p.isExpiringToday).length;
  int get thisWeekCount => _allProducts.where((p) => p.isThisWeek).length;
  int get alertCount    => _allProducts.where((p) => p.isAlert).length;
  int get validCount    => _allProducts.where((p) => !p.isExpired && p.daysUntilExpiry > 30).length;

  Future<void> init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    await loadProducts();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    try {
      final products = await _firestoreService.getExpiryProducts();
      _allProducts = products;
      _applyFilters();
      _syncDiscounts();
    } catch (e) {
      _errorMessage = 'Failed to load products. Please try again.';
      _allProducts = [];
      _filteredProducts = [];
    }
  }

  Future<void> _syncDiscounts() async {
    for (final product in _allProducts) {
      final computed = _computeDiscount(product.daysUntilExpiry);
      if ((product.discountPercent - computed).abs() > 0.01) {
        if (computed > 0) {
          await _firestoreService.applyDiscount(product.id, computed);
        } else {
          await _firestoreService.removeDiscount(product.id);
        }
      }
    }
  }

  double _computeDiscount(int days) {
    if (days < 0)  return 70.0;
    if (days == 0) return 50.0;
    if (days == 1) return 40.0;
    if (days <= 3) return 25.0;
    if (days <= 7) return 10.0;
    return 0.0;
  }

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  void changeTab(String tab) {
    _selectedTab = tab;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    List<ExpiryProductModel> filtered = List.from(_allProducts);

    switch (_selectedTab) {
      case 'Expired':
        filtered = filtered.where((p) => p.isExpired).toList();
        break;
      case 'Today':
        filtered = filtered.where((p) => p.isExpiringToday).toList();
        break;
      case 'This Week':
        filtered = filtered.where((p) => p.isThisWeek).toList();
        break;
      case 'Alert':
        filtered = filtered.where((p) => p.isAlert).toList();
        break;
      default:
        break;
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) =>
      p.name.toLowerCase().contains(_searchQuery) ||
          p.category.toLowerCase().contains(_searchQuery) ||
          (p.barcode?.toLowerCase().contains(_searchQuery) ?? false)
      ).toList();
    }

    filtered.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    _filteredProducts = filtered;
    notifyListeners();
  }

  // ── Export with BuildContext for SnackBar ─────────────────────────
  Future<void> exportReport(BuildContext context) async {
    try {
      if (_allProducts.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No products to export')),
        );
        return;
      }

      final csvContent = _generateCSV();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'expiry_report_$timestamp.csv';

      // Open native Save dialog
      final FileSaveLocation? result = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: [
          const XTypeGroup(label: 'CSV Files', extensions: ['csv']),
        ],
      );

      // User cancelled
      if (result == null) return;

      final file = File(result.path);
      await file.writeAsString(csvContent);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report exported successfully!\nSaved to: ${result.path}'),
          duration: const Duration(seconds: 6),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _generateCSV() {
    final buffer = StringBuffer();
    buffer.writeln('Product Name,Category,Expiry Date,Days Until Expiry,Status,Discount %,Original Price,Discounted Price,Barcode');

    for (var p in _allProducts) {
      String status;
      if (p.isExpired)            status = 'Expired';
      else if (p.isExpiringToday) status = 'Expiring Today';
      else if (p.isThisWeek)      status = 'This Week';
      else if (p.isAlert)         status = 'Alert Zone';
      else                        status = 'Valid';

      buffer.writeln(
          '"${_esc(p.name)}",'
              '"${_esc(p.category)}",'
              '${p.expiryDate.toIso8601String().split('T').first},'
              '${p.daysUntilExpiry},'
              '"$status",'
              '${p.discountPercent},'
              '${p.originalPrice.toStringAsFixed(2)},'
              '${p.discountedPrice.toStringAsFixed(2)},'
              '"${_esc(p.barcode ?? '')}"'
      );
    }

    buffer.writeln();
    buffer.writeln('Summary');
    buffer.writeln('Total,${_allProducts.length}');
    buffer.writeln('Expired,$expiredCount');
    buffer.writeln('Today,$todayCount');
    buffer.writeln('This Week,$thisWeekCount');
    buffer.writeln('Alert,$alertCount');
    buffer.writeln('Valid,$validCount');
    return buffer.toString();
  }

  String _esc(String v) => v.replaceAll('"', '""');
}