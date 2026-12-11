import 'package:naiyo/features/customer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';

class PromoOfferModel extends PromoOffer {
  const PromoOfferModel({
    required super.id,
    required super.eyebrow,
    required super.title,
    required super.subtitle,
    required super.promoCode,
    super.imageUrl,
    super.categoryImages,
    super.galleryImages,
  });

  factory PromoOfferModel.fromJson(Map<String, dynamic> json) {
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

    final rawGallery = (json['gallery_images'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .where((path) => path.isNotEmpty)
        .toList();

    return PromoOfferModel(
      id: json['id'] as String? ?? '',
      eyebrow: json['eyebrow'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      promoCode: json['promo_code'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      categoryImages: parsedCategoryImages,
      galleryImages: rawGallery,
    );
  }
}
