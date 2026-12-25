import 'package:naiyo/core/network/json_parsers.dart';

/// Domain entity representing a service item in the salon's catalog.
class MerchantServiceItem {
  const MerchantServiceItem({
    required this.id,
    this.masterServiceId = '',
    required this.name,
    required this.category,
    this.subcategoryName = '',
    required this.durationMinutes,
    required this.price,
    required this.description,
    this.isActive = true,
  });

  final String id;
  final String masterServiceId;
  final String name;
  final String category;
  final String subcategoryName;
  final int durationMinutes;
  final double price;
  final String description;
  final bool isActive;

  factory MerchantServiceItem.fromJson(Map<String, dynamic> json) {
    return MerchantServiceItem(
      id: parseJsonString(json['id']),
      masterServiceId: parseJsonString(
        json['masterServiceId'] ?? json['master_service_id'],
      ),
      name: parseJsonString(
        json['name'] ?? json['service_name'] ?? json['serviceName'],
      ),
      category: parseJsonString(json['category'], 'General'),
      subcategoryName: parseJsonString(
        json['subcategoryName'] ??
            json['subcategory_name'] ??
            json['masterSubcategoryName'] ??
            json['master_subcategory_name'],
      ),
      durationMinutes: parseJsonInt(
        json['durationMinutes'] ??
            json['duration_minutes'] ??
            json['duration'] ??
            json['totalMinutes'],
        30,
      ),
      price: parseJsonDouble(json['price']),
      description: parseJsonString(json['description']),
      isActive: parseJsonBool(json['isActive'] ?? json['is_active'], true),
    );
  }

  MerchantServiceItem copyWith({
    String? masterServiceId,
    String? name,
    String? category,
    String? subcategoryName,
    int? durationMinutes,
    double? price,
    String? description,
    bool? isActive,
  }) {
    return MerchantServiceItem(
      id: id,
      masterServiceId: masterServiceId ?? this.masterServiceId,
      name: name ?? this.name,
      category: category ?? this.category,
      subcategoryName: subcategoryName ?? this.subcategoryName,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }
}
