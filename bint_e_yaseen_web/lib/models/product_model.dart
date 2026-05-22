import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

class FlexibleDateTimeConverter
    implements JsonConverter<DateTime?, dynamic> {
  const FlexibleDateTimeConverter();

  @override
  DateTime? fromJson(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    // Handle Firestore Timestamp map (from firedart on desktop side)
    if (value is Map && value.containsKey('seconds')) {
      return DateTime.fromMillisecondsSinceEpoch(
          (value['seconds'] as int) * 1000);
    }
    // Handle Firestore Timestamp object (from cloud_firestore on web side)
    try {
      return (value as dynamic).toDate() as DateTime;
    } catch (_) {}
    return null;
  }

  @override
  dynamic toJson(DateTime? date) => date?.toIso8601String();
}

@JsonSerializable()
class ProductModel {
  final String id;
  final String name;
  final String? barcode;
  final double price;
  final int stockQty;
  final int minStock;
  final String? category;
  final String? description;
  final String? imageUrl;

  @FlexibleDateTimeConverter()
  final DateTime? expiryDate;

  final String? promotionId;

  @FlexibleDateTimeConverter()
  final DateTime? createdAt;

  @FlexibleDateTimeConverter()
  final DateTime? updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    this.barcode,
    required this.price,
    required this.stockQty,
    this.minStock = 10,
    this.category,
    this.description,
    this.imageUrl,
    this.expiryDate,
    this.promotionId,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
}