// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InventoryLogModel _$InventoryLogModelFromJson(Map<String, dynamic> json) =>
    InventoryLogModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      oldQuantity: (json['oldQuantity'] as num).toInt(),
      newQuantity: (json['newQuantity'] as num).toInt(),
      change: (json['change'] as num).toInt(),
      reason: json['reason'] as String,
      performedBy: json['performedBy'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$InventoryLogModelToJson(InventoryLogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'productName': instance.productName,
      'oldQuantity': instance.oldQuantity,
      'newQuantity': instance.newQuantity,
      'change': instance.change,
      'reason': instance.reason,
      'performedBy': instance.performedBy,
      'timestamp': instance.timestamp.toIso8601String(),
    };
