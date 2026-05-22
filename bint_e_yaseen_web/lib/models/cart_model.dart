import 'package:json_annotation/json_annotation.dart';
import 'product_model.dart';   // Import ProductModel if needed

part 'cart_model.g.dart';

@JsonSerializable()
class CartItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String? imageUrl;
  final String? category;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    this.imageUrl,
    this.category,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
  Map<String, dynamic> toJson() => _$CartItemToJson(this);
}

@JsonSerializable()
class CartModel {
  final String userId;
  final List<CartItem> items;
  final double subtotal;
  final double total;
  final int itemCount;

  @FlexibleDateTimeConverter()
  final DateTime? lastUpdated;

  CartModel({
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.itemCount,
    this.lastUpdated,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) => _$CartModelFromJson(json);
  Map<String, dynamic> toJson() => _$CartModelToJson(this);

  // Helper method
  bool get isEmpty => items.isEmpty;
}