import 'package:naiyo/core/network/json_parsers.dart';

/// Domain entity representing a service item in the salon's catalog.
class MerchantServiceItem {
  const MerchantServiceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.price,
    required this.description,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String category;
  final int durationMinutes;
  final double price;
  final String description;
  final bool isActive;

  factory MerchantServiceItem.fromJson(Map<String, dynamic> json) {
    return MerchantServiceItem(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      category: parseJsonString(json['category'], 'General'),
      durationMinutes: parseJsonInt(
        json['durationMinutes'] ?? json['duration_minutes'],
        30,
      ),
      price: parseJsonDouble(json['price']),
      description: parseJsonString(json['description']),
      isActive: parseJsonBool(json['isActive'] ?? json['is_active'], true),
    );
  }

  MerchantServiceItem copyWith({
    String? name,
    String? category,
    int? durationMinutes,
    double? price,
    String? description,
    bool? isActive,
  }) {
    return MerchantServiceItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }
}
