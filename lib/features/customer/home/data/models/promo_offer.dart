import 'package:naiyo/features/customer/home/data/models/studio_category.dart';

/// Highlighted promotional offer banner displayed on Customer Home.
class PromoOffer {
  const PromoOffer({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.promoCode,
    this.imageUrl,
    this.categoryImages = const {},
    this.galleryImages = const [],
  });

  final String id;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String promoCode;
  final String? imageUrl;
  final Map<StudioCategory, String> categoryImages;
  final List<String> galleryImages;

  /// Resolves the most relevant image for the active [category] and [variationIndex].
  String? resolveImage({
    StudioCategory category = StudioCategory.all,
    int variationIndex = 0,
  }) {
    if (category != StudioCategory.all) {
      final matched = categoryImages[category];
      if (matched != null && matched.isNotEmpty) {
        return matched;
      }
    }
    if (galleryImages.isNotEmpty) {
      return galleryImages[variationIndex % galleryImages.length];
    }
    return imageUrl;
  }
}
