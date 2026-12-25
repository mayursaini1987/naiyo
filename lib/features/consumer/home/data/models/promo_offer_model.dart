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
    super.discountLabel,
    super.description,
    super.isGlobal,
    super.isPersonal,
    super.location,
    super.imageUrl,
    super.categoryImages,
    super.galleryImages,
  });

  factory PromoOfferModel.fromJson(Map<String, dynamic> json) {
    final rawCategoryImages = json['categoryImages'] ?? json['category_images'];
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
    final location = parseJsonNullableString(
      json['location'] ?? json['targetLocation'] ?? json['target_location'],
    );
    final scope = parseJsonString(
      json['targetScope'] ?? json['target_scope'],
      location == null ? 'global' : 'location',
    );
    final isGlobal = parseJsonBool(
      json['isGlobal'] ?? json['is_global'],
      scope == 'global',
    );
    final discountLabel = parseJsonString(
      json['discountLabel'] ?? json['discount_label'],
    );
    final description = parseJsonString(json['description']);
    final subtitle = parseJsonString(
      json['subtitle'],
      description.isNotEmpty ? description : discountLabel,
    );

    return PromoOfferModel(
      id: parseJsonString(json['id']),
      eyebrow: parseJsonString(
        json['eyebrow'],
        isGlobal ? 'Global offer' : 'Nearby offer',
      ),
      title: parseJsonString(json['title']),
      subtitle: subtitle,
      promoCode: parseJsonString(json['promoCode'] ?? json['promo_code']),
      discountLabel: discountLabel,
      description: description,
      isGlobal: isGlobal,
      isPersonal: scope == 'consumer',
      location: location,
      imageUrl: parseJsonNullableString(json['imageUrl'] ?? json['image_url']),
      categoryImages: parsedCategoryImages,
      galleryImages: rawGallery,
    );
  }
}
