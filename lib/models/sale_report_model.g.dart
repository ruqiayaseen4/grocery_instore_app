// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleReportModel _$SaleReportModelFromJson(Map<String, dynamic> json) =>
    SaleReportModel(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      totalSales: (json['totalSales'] as num).toDouble(),
      totalOrders: (json['totalOrders'] as num).toInt(),
      averageOrderValue: (json['averageOrderValue'] as num).toDouble(),
      categorySales: (json['categorySales'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      generatedBy: json['generatedBy'] as String,
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );

Map<String, dynamic> _$SaleReportModelToJson(SaleReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date.toIso8601String(),
      'totalSales': instance.totalSales,
      'totalOrders': instance.totalOrders,
      'averageOrderValue': instance.averageOrderValue,
      'categorySales': instance.categorySales,
      'generatedBy': instance.generatedBy,
      'generatedAt': instance.generatedAt.toIso8601String(),
    };
