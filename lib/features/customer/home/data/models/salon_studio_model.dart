import 'package:naiyo/features/customer/home/domain/entities/salon_studio.dart';
import 'package:naiyo/features/customer/home/domain/entities/studio_category.dart';

class SalonStudioModel extends SalonStudio {
  const SalonStudioModel({
    required super.id,
    required super.name,
    required super.isVerified,
    required super.rating,
    required super.distanceMiles,
    required super.nextSlot,
    required super.startingPrice,
    required super.categories,
    super.isOpenNow,
    super.imageUrl,
  });

  factory SalonStudioModel.fromJson(Map<String, dynamic> json) {
    final rawCategories = (json['categories'] as List<dynamic>? ?? [])
        .whereType<String>()
        .map(
          (name) => StudioCategory.values.firstWhere(
            (c) => c.name == name,
            orElse: () => StudioCategory.all,
          ),
        )
        .toList();

    return SalonStudioModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      isVerified: json['is_verified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      distanceMiles: (json['distance_miles'] as num?)?.toDouble() ?? 0.0,
      nextSlot: json['next_slot'] as String? ?? '',
      startingPrice: (json['starting_price'] as num?)?.toInt() ?? 0,
      categories: rawCategories,
      isOpenNow: json['is_open_now'] as bool? ?? true,
      imageUrl: json['image_url'] as String?,
    );
  }
}
