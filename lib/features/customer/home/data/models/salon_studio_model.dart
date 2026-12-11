import 'package:naiyo/features/customer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';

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
    super.galleryImages,
    super.categoryImages,
    super.subtitle,
    super.reviewCount,
    super.address,
    super.about,
    super.offerings,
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

    final rawGallery = (json['gallery_images'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .where((path) => path.isNotEmpty)
        .toList();

    final rawCategoryImages =
        json['category_images'] as Map<String, dynamic>? ?? const {};
    final parsedCategoryImages = <StudioCategory, String>{};
    for (final entry in rawCategoryImages.entries) {
      final value = entry.value;
      if (value is! String || value.isEmpty) continue;
      for (final category in StudioCategory.values) {
        if (category.name == entry.key) {
          parsedCategoryImages[category] = value;
          break;
        }
      }
    }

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
      galleryImages: rawGallery,
      categoryImages: parsedCategoryImages,
      subtitle: json['subtitle'] as String? ?? '',
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      address: json['address'] as String? ?? '',
      about: json['about'] as String? ?? '',
    );
  }
}
