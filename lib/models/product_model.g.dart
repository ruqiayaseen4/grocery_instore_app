// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      barcode: json['barcode'] as String?,
      price: (json['price'] as num).toDouble(),
      stockQty: (json['stockQty'] as num).toInt(),
      minStock: (json['minStock'] as num?)?.toInt() ?? 10,
      category: json['category'] as String?,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      expiryDate:
          const FlexibleDateTimeConverter().fromJson(json['expiryDate']),
      promotionId: json['promotionId'] as String?,
      createdAt: const FlexibleDateTimeConverter().fromJson(json['createdAt']),
      updatedAt: const FlexibleDateTimeConverter().fromJson(json['updatedAt']),
    );

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'barcode': instance.barcode,
      'price': instance.price,
      'stockQty': instance.stockQty,
      'minStock': instance.minStock,
      'category': instance.category,
      'description': instance.description,
      'imageUrl': instance.imageUrl,
      'expiryDate':
          const FlexibleDateTimeConverter().toJson(instance.expiryDate),
      'promotionId': instance.promotionId,
      'createdAt': const FlexibleDateTimeConverter().toJson(instance.createdAt),
      'updatedAt': const FlexibleDateTimeConverter().toJson(instance.updatedAt),
    };
