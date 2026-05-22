import 'package:json_annotation/json_annotation.dart';
import '../core/utils/flexible_date_converter.dart';   // ← Add this

part 'category_model.g.dart';

@JsonSerializable()
class CategoryModel {
  final String id;
  final String name;
  final String? imageUrl;
  final String? description;
  final bool isActive;

  @FlexibleDateTimeConverter()
  final DateTime? createdAt;

  @FlexibleDateTimeConverter()
  final DateTime? updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.description,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => _$CategoryModelFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
}