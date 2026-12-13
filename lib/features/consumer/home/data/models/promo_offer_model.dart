import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';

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
        json['categoryImages'] ?? json['category_images'];
    final parsedCategoryImages = <StudioCategory, String>{};
    if (rawCategoryImages is Map) {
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
    }

    final rawGalleryList =
        (json['galleryImages'] ?? json['gallery_images']) as List<dynamic>? ??
            const [];
    final rawGallery = rawGalleryList
        .whereType<String>()
        .where((path) => path.isNotEmpty)
        .toList();

    return PromoOfferModel(
      id: parseJsonString(json['id']),
      eyebrow: parseJsonString(json['eyebrow'], 'Featured Offer'),
      title: parseJsonString(json['title']),
      subtitle: parseJsonString(json['subtitle']),
      promoCode: parseJsonString(
        json['promoCode'] ?? json['promo_code'] ?? json['discountLabel'],
      ),
      imageUrl: (json['imageUrl'] ?? json['image_url']) as String?,
      categoryImages: parsedCategoryImages,
      galleryImages: rawGallery,
    );
  }
}
