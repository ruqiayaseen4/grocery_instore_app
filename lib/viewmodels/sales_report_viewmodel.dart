import 'package:flutter/material.dart';
import '../models/sale_report_model.dart';
import '../services/sales_report_service.dart';

class SalesReportViewModel extends ChangeNotifier {
  final SalesReportService _reportService = SalesReportService();

  List<SaleReportModel> _reports = [];
  List<SaleReportModel> get reports => _reports;

  bool _isLoading = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  SalesReportViewModel() {
    loadReports();
  }

  Future<void> loadReports({int limit = 30}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final reportsStream = _reportService.getReports(limit: limit);
      _reports = await reportsStream.first;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load reports: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> generateDailyReport(DateTime date) async {
    try {
      await _reportService.generateDailyReport(date);
      loadReports(); // refresh list
    } catch (e) {
      _errorMessage = 'Failed to generate report: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}