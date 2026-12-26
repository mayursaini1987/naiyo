import 'package:naiyo/core/network/json_parsers.dart';

/// Studio-specific pricing and duration for a master catalog service.
class StudioServicePricing {
  const StudioServicePricing({
    required this.studioId,
    required this.serviceId,
    required this.masterServiceId,
    required this.name,
    required this.category,
    required this.subcategoryName,
    required this.price,
    required this.durationMinutes,
  });

  final String studioId;
  final String serviceId;
  final String masterServiceId;
  final String name;
  final String category;
  final String subcategoryName;
  final double price;
  final int durationMinutes;

  factory StudioServicePricing.fromJson(Map<String, dynamic> json) {
    return StudioServicePricing(
      studioId: parseJsonString(json['studioId'] ?? json['studio_id']),
      serviceId: parseJsonString(
        json['studioServiceId'] ?? json['serviceId'] ?? json['service_id'],
      ),
      masterServiceId: parseJsonString(
        json['masterServiceId'] ?? json['master_service_id'],
      ),
      name: parseJsonString(json['name'] ?? json['serviceName']),
      category: parseJsonString(json['category']),
      subcategoryName: parseJsonString(
        json['subcategoryName'] ?? json['subcategory_name'],
      ),
      price: parseJsonDouble(json['price']),
      durationMinutes: parseJsonInt(
        json['durationMinutes'] ?? json['duration_minutes'],
      ),
    );
  }
}
