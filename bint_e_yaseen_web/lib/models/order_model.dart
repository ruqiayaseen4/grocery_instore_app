import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_model.g.dart';

class TimestampConverter implements JsonConverter<DateTime, dynamic> {
  const TimestampConverter();

  @override
  DateTime fromJson(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String)    return DateTime.tryParse(value) ?? DateTime.now();
    if (value is int)       return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.now();
  }

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

@JsonSerializable()
class OrderItem {
  final String productId;
  final String name;
  final double price;
  final int    quantity;

  OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);

  Map<String, dynamic> toJson() => _$OrderItemToJson(this);
}

@JsonSerializable(explicitToJson: true)   // 👈 THIS is the fix
class OrderModel {
  final String  id;
  final String  cashierId;
  final String? customerId;
  final List<OrderItem> items;
  final double  subtotal;
  final double  total;
  final String  paymentMethod;
  final String  status;

  @TimestampConverter()
  final DateTime orderDate;

  OrderModel({
    required this.id,
    required this.cashierId,
    this.customerId,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.orderDate,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderModelToJson(this);
}