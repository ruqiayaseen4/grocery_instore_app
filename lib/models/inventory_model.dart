import 'package:json_annotation/json_annotation.dart';

part 'inventory_model.g.dart';

@JsonSerializable()
class InventoryLogModel {
  final String id;
  final String productId;
  final String productName;
  final int oldQuantity;
  final int newQuantity;
  final int change; // positive = added, negative = removed/sold
  final String reason; // e.g., "Sale", "Restock", "Adjustment", "Return"
  final String performedBy; // user uid or name
  final DateTime timestamp;

  InventoryLogModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.oldQuantity,
    required this.newQuantity,
    required this.change,
    required this.reason,
    required this.performedBy,
    required this.timestamp,
  });

  factory InventoryLogModel.fromJson(Map<String, dynamic> json) => _$InventoryLogModelFromJson(json);
  Map<String, dynamic> toJson() => _$InventoryLogModelToJson(this);
}