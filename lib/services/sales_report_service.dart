import 'package:firedart/firedart.dart';
import 'package:flutter/foundation.dart';

import '../models/sale_report_model.dart';

class SalesReportService {
  final Firestore _firestore = Firestore.instance;
  final String _collection = 'sales_reports';

  Future<String> generateDailyReport(DateTime date) async {
    try {
      final report = SaleReportModel(
        id: '',
        date: date,
        totalSales: 0.0,
        totalOrders: 0,
        averageOrderValue: 0.0,
        categorySales: {},
        generatedBy: 'system',
        generatedAt: DateTime.now(),
      );

      final doc =
      await _firestore.collection(_collection).add(report.toJson());
      return doc.id;
    } catch (e) {
      debugPrint('Error generating report: $e');
      rethrow;
    }
  }

  Stream<List<SaleReportModel>> getReports({int limit = 30}) async* {
    try {
      final docs = await _firestore.collection(_collection).get();
      final reports = docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.map);
        data['id'] = doc.id;
        return SaleReportModel.fromJson(data);
      }).toList();

      reports.sort((a, b) => b.date.compareTo(a.date));
      yield reports.take(limit).toList();
    } catch (e) {
      debugPrint('Error fetching reports: $e');
      yield [];
    }
  }
}