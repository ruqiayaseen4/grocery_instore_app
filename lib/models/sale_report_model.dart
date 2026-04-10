import 'package:json_annotation/json_annotation.dart';

part 'sale_report_model.g.dart';

@JsonSerializable()
class SaleReportModel {
  final String id;
  final DateTime date;
  final double totalSales;
  final int totalOrders;
  final double averageOrderValue;
  final Map<String, double> categorySales; // e.g., {"Vegetables": 4500.0}
  final String generatedBy; // user uid
  final DateTime generatedAt;

  SaleReportModel({
    required this.id,
    required this.date,
    required this.totalSales,
    required this.totalOrders,
    required this.averageOrderValue,
    required this.categorySales,
    required this.generatedBy,
    required this.generatedAt,
  });

  factory SaleReportModel.fromJson(Map<String, dynamic> json) => _$SaleReportModelFromJson(json);
  Map<String, dynamic> toJson() => _$SaleReportModelToJson(this);
}