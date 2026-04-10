import 'package:firedart/firedart.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expiry_product_model.g.dart';

@JsonSerializable()
class ExpiryProductModel {
  final String id;
  final String name;
  final String category;
  final DateTime expiryDate;
  final int stockQty;
  final String? barcode;
  final double originalPrice;
  final double discountPercent;

  ExpiryProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.expiryDate,
    required this.stockQty,
    this.barcode,
    this.originalPrice = 0.0,
    this.discountPercent = 0.0,
  });

  factory ExpiryProductModel.fromJson(Map<String, dynamic> json) =>
      _$ExpiryProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExpiryProductModelToJson(this);

  // Firestore document parser
  factory ExpiryProductModel.fromDocument(Document doc) {
    final data = doc.map;
    final DateTime expiry = _parseExpiryDate(data['expiryDate']);

    return ExpiryProductModel(
      id: doc.id,
      name: data['name']?.toString() ?? 'Unknown Product',
      category: data['category']?.toString() ?? 'Uncategorized',
      expiryDate: expiry,
      stockQty: (data['stockQty'] as num?)?.toInt() ?? 0,
      barcode: data['barcode']?.toString(),
      originalPrice: (data['price'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (data['discountPercent'] as num?)?.toDouble()
          ?? _computeDiscount(expiry),
    );
  }

  static DateTime _parseExpiryDate(dynamic rawExpiry) {
    if (rawExpiry == null) return DateTime.now().add(const Duration(days: 30));
    if (rawExpiry is DateTime) return rawExpiry;
    if (rawExpiry is Map && rawExpiry.containsKey('seconds')) {
      try {
        return DateTime.fromMillisecondsSinceEpoch(
            (rawExpiry['seconds'] as int) * 1000);
      } catch (_) {}
    }
    return DateTime.now().add(const Duration(days: 30));
  }

  static double _computeDiscount(DateTime expiry) {
    final days = expiry.difference(DateTime.now()).inDays;
    if (days < 0)  return 70.0;
    if (days == 0) return 50.0;
    if (days == 1) return 40.0;
    if (days <= 3) return 25.0;
    if (days <= 7) return 10.0;
    return 0.0;
  }

  // Computed getters
  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;
  bool get isExpired       => daysUntilExpiry < 0;
  bool get isExpiringToday => daysUntilExpiry == 0;
  bool get isThisWeek      => daysUntilExpiry > 0 && daysUntilExpiry <= 7;
  bool get isAlert         => daysUntilExpiry <= 7 && daysUntilExpiry >= 0;
  bool get hasDiscount     => discountPercent > 0;

  double get discountedPrice =>
      originalPrice > 0 ? originalPrice * (1 - discountPercent / 100) : 0.0;

  String get discountLabel =>
      hasDiscount ? '${discountPercent.toStringAsFixed(0)}% OFF' : '';

  String get autoDiscountNote {
    if (isExpired)            return 'Expired — 70% off / remove from shelf';
    if (isExpiringToday)      return 'Expires today — 50% off';
    if (daysUntilExpiry == 1) return 'Expires tomorrow — 40% off';
    if (daysUntilExpiry <= 3) return 'Expires in $daysUntilExpiry days — 25% off';
    if (daysUntilExpiry <= 7) return 'Expires in $daysUntilExpiry days — 10% off';
    return '';
  }
}