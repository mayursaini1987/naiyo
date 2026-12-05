import 'package:naiyo/features/customer/home/domain/entities/promo_offer.dart';

class PromoOfferModel extends PromoOffer {
  const PromoOfferModel({
    required super.id,
    required super.eyebrow,
    required super.title,
    required super.subtitle,
    required super.promoCode,
    super.imageUrl,
  });

  factory PromoOfferModel.fromJson(Map<String, dynamic> json) {
    return PromoOfferModel(
      id: json['id'] as String? ?? '',
      eyebrow: json['eyebrow'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      promoCode: json['promo_code'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
    );
  }
}
