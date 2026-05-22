// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItem _$CartItemFromJson(Map<String, dynamic> json) => CartItem(
      productId: json['productId'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String?,
    );

Map<String, dynamic> _$CartItemToJson(CartItem instance) => <String, dynamic>{
      'productId': instance.productId,
      'name': instance.name,
      'price': instance.price,
      'quantity': instance.quantity,
      'imageUrl': instance.imageUrl,
      'category': instance.category,
    };

CartModel _$CartModelFromJson(Map<String, dynamic> json) => CartModel(
      userId: json['userId'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      itemCount: (json['itemCount'] as num).toInt(),
      lastUpdated:
          const FlexibleDateTimeConverter().fromJson(json['lastUpdated']),
    );

Map<String, dynamic> _$CartModelToJson(CartModel instance) => <String, dynamic>{
      'userId': instance.userId,
      'items': instance.items,
      'subtotal': instance.subtotal,
      'total': instance.total,
      'itemCount': instance.itemCount,
      'lastUpdated':
          const FlexibleDateTimeConverter().toJson(instance.lastUpdated),
    };
