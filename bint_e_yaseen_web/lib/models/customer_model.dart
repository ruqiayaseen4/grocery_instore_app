import 'package:json_annotation/json_annotation.dart';

part 'customer_model.g.dart';

@JsonSerializable()
class CustomerModel {
  final String id;
  final String name;
  final String? customerId; // custom ID like #0001
  final String email;
  final String phone;
  final String type; // VIP, Premium, Mid Tier, Regular
  final int loyaltyPoints;
  final int ordersCount;
  final double totalSpent;
  final DateTime? lastOrderDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerModel({
    required this.id,
    required this.name,
    this.customerId,
    required this.email,
    required this.phone,
    required this.type,
    this.loyaltyPoints = 0,
    this.ordersCount = 0,
    this.totalSpent = 0.0,
    this.lastOrderDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => _$CustomerModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerModelToJson(this);
}