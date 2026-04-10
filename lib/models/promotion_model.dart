import 'package:json_annotation/json_annotation.dart';

part 'promotion_model.g.dart';

class FlexibleDateTimeConverter implements JsonConverter<DateTime?, dynamic> {
  const FlexibleDateTimeConverter();

  @override
  DateTime? fromJson(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  @override
  dynamic toJson(DateTime? date) => date?.toIso8601String();
}

@JsonSerializable()
class PromotionModel {
  final String id;
  final String name;           // ✅ was 'title', now matches Firestore
  final String description;
  final String discountType;   // 'percentage' | 'buy_x_get_y'
  final double discountRate;   // % value
  final String discountText;   // for buy_x_get_y
  final List<String> productIds; // empty = all products
  final bool applyToAll;       // ✅ new: true = all products
  final bool isAutoExpiry;     // ✅ new: true = created by expiry system

  @FlexibleDateTimeConverter()
  final DateTime? startDate;

  @FlexibleDateTimeConverter()
  final DateTime? endDate;

  final bool isActive;

  @FlexibleDateTimeConverter()
  final DateTime? createdAt;

  @FlexibleDateTimeConverter()
  final DateTime? updatedAt;

  PromotionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.discountType,
    required this.discountRate,
    this.discountText = '',
    required this.productIds,
    this.applyToAll = false,
    this.isAutoExpiry = false,
    this.startDate,
    this.endDate,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory PromotionModel.fromJson(Map<String, dynamic> json) =>
      _$PromotionModelFromJson(json);
  Map<String, dynamic> toJson() => _$PromotionModelToJson(this);

  bool get isValid =>
      isActive &&
          startDate != null &&
          endDate != null &&
          DateTime.now().isAfter(startDate!) &&
          DateTime.now().isBefore(endDate!);

  /// Applies to a given productId based on applyToAll flag
  bool appliesToProduct(String productId) {
    if (applyToAll) return true;
    return productIds.contains(productId);
  }
}