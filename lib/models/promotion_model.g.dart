// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promotion_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromotionModel _$PromotionModelFromJson(Map<String, dynamic> json) =>
    PromotionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      discountType: json['discountType'] as String,
      discountRate: (json['discountRate'] as num).toDouble(),
      discountText: json['discountText'] as String? ?? '',
      productIds: (json['productIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      applyToAll: json['applyToAll'] as bool? ?? false,
      isAutoExpiry: json['isAutoExpiry'] as bool? ?? false,
      startDate: const FlexibleDateTimeConverter().fromJson(json['startDate']),
      endDate: const FlexibleDateTimeConverter().fromJson(json['endDate']),
      isActive: json['isActive'] as bool,
      createdAt: const FlexibleDateTimeConverter().fromJson(json['createdAt']),
      updatedAt: const FlexibleDateTimeConverter().fromJson(json['updatedAt']),
    );

Map<String, dynamic> _$PromotionModelToJson(PromotionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'discountType': instance.discountType,
      'discountRate': instance.discountRate,
      'discountText': instance.discountText,
      'productIds': instance.productIds,
      'applyToAll': instance.applyToAll,
      'isAutoExpiry': instance.isAutoExpiry,
      'startDate': const FlexibleDateTimeConverter().toJson(instance.startDate),
      'endDate': const FlexibleDateTimeConverter().toJson(instance.endDate),
      'isActive': instance.isActive,
      'createdAt': const FlexibleDateTimeConverter().toJson(instance.createdAt),
      'updatedAt': const FlexibleDateTimeConverter().toJson(instance.updatedAt),
    };
