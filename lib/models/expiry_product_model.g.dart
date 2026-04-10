// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expiry_product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpiryProductModel _$ExpiryProductModelFromJson(Map<String, dynamic> json) =>
    ExpiryProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      stockQty: (json['stockQty'] as num).toInt(),
      barcode: json['barcode'] as String?,
      originalPrice: (json['originalPrice'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$ExpiryProductModelToJson(ExpiryProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'expiryDate': instance.expiryDate.toIso8601String(),
      'stockQty': instance.stockQty,
      'barcode': instance.barcode,
      'originalPrice': instance.originalPrice,
      'discountPercent': instance.discountPercent,
    };
