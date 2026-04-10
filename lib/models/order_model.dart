import 'package:json_annotation/json_annotation.dart';

part 'order_model.g.dart';

@JsonSerializable()
class OrderItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);
  Map<String, dynamic> toJson() => _$OrderItemToJson(this);
}

@JsonSerializable()
class OrderModel {
  final String id;
  final String cashierId;
  final String? customerId;
  final List<OrderItem> items;
  final double subtotal;
  final double total;
  final String paymentMethod; // cash, card, mobile
  final DateTime orderDate;
  final String status; // completed, pending, cancelled

  OrderModel({
    required this.id,
    required this.cashierId,
    this.customerId,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.paymentMethod,
    required this.orderDate,
    required this.status,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderModelToJson(this);
}