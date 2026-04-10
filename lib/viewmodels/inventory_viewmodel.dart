import 'dart:io';

import 'package:csv/csv.dart';
import 'package:firedart/firedart.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/product_model.dart';

class InventoryViewModel extends ChangeNotifier {
  final Firestore _firestore = Firestore.instance;

  List<ProductModel> _allProducts = [];
  List<ProductModel> _lowStockProducts = [];
  List<ProductModel> _expiringProducts = [];

  String _selectedTab = 'All Items';

  List<ProductModel> get allProducts => _allProducts;
  List<ProductModel> get lowStockProducts => _lowStockProducts;
  List<ProductModel> get expiringProducts => _expiringProducts;
  String get selectedTab => _selectedTab;

  int get inStockCount =>
      _allProducts.where((p) => p.stockQty > p.minStock).length;
  int get lowStockCount => _lowStockProducts.length;
  int get criticalCount => _allProducts
      .where((p) => p.stockQty <= 0 || p.stockQty < p.minStock / 2)
      .length;

  bool _isLoading = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  InventoryViewModel() {
    loadInventory();
  }

  Future<void> loadInventory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<Document> docs =
      await _firestore.collection('products').get();

      final products = docs.map((doc) {
        final Map<String, dynamic> data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;

        // Convert Firestore Timestamp maps to ISO strings before fromJson
        for (final field in ['expiryDate', 'createdAt', 'updatedAt']) {
          final raw = data[field];
          if (raw is Map && raw.containsKey('seconds')) {
            data[field] = DateTime.fromMillisecondsSinceEpoch(
                (raw['seconds'] as int) * 1000)
                .toIso8601String();
          }
        }

        return ProductModel.fromJson(data);
      }).toList();

      _allProducts = products;

      _lowStockProducts = products
          .where((p) => p.stockQty <= p.minStock && p.stockQty > 0)
          .toList();

      _expiringProducts = products.where((p) {
        if (p.expiryDate == null) return false;
        final daysLeft = p.expiryDate!.difference(DateTime.now()).inDays;
        return daysLeft <= 7 && daysLeft >= 0;
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading inventory: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void changeTab(String tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  List<ProductModel> getFilteredProducts() {
    switch (_selectedTab) {
      case 'Low Stock':
        return lowStockProducts;
      case 'Expiring':
        return expiringProducts;
      default:
        return allProducts;
    }
  }

  int getDaysUntilExpiry(ProductModel product) {
    if (product.expiryDate == null) return 999;
    return product.expiryDate!.difference(DateTime.now()).inDays;
  }

  Future<void> exportToCSV(BuildContext context) async {
    try {
      final products = getFilteredProducts();

      if (products.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No products to export')),
        );
        return;
      }

      // Build CSV data
      List<List<dynamic>> csvData = [];
      csvData.add([
        'Product Name',
        'Category',
        'Stock Quantity',
        'Minimum Stock',
        'Status',
        'Expiry Date',
        'Days Until Expiry',
      ]);

      for (var p in products) {
        String status = 'GOOD';
        if (p.stockQty <= 0 || p.stockQty < p.minStock / 2) {
          status = 'CRITICAL';
        } else if (p.stockQty <= p.minStock) {
          status = 'LOW';
        }

        String expiryStr = 'N/A';
        String daysLeftStr = 'N/A';
        if (p.expiryDate != null) {
          expiryStr = DateFormat('yyyy-MM-dd').format(p.expiryDate!);
          final daysLeft = p.expiryDate!.difference(DateTime.now()).inDays;
          daysLeftStr = daysLeft >= 0 ? '$daysLeft days' : 'Expired';
        }

        csvData.add([
          p.name,
          p.category ?? 'N/A',
          p.stockQty,
          p.minStock,
          status,
          expiryStr,
          daysLeftStr,
        ]);
      }

      final csvString = const ListToCsvConverter().convert(csvData);
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'inventory_export_$timestamp.csv';

      // Open native Save dialog so user picks the location
      final FileSaveLocation? result = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: [
          const XTypeGroup(label: 'CSV Files', extensions: ['csv']),
        ],
      );

      // User cancelled the dialog
      if (result == null) return;

      final file = File(result.path);
      await file.writeAsString(csvString);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported successfully!\nSaved to: ${result.path}'),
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

  Future<void> refresh() async {
    await loadInventory();
  }
}