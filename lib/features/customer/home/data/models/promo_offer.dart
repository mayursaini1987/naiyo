/// Highlighted promotional offer banner displayed on Customer Home.
class PromoOffer {
  const PromoOffer({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.promoCode,
    this.imageUrl,
  });

  final String id;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String promoCode;
  final String? imageUrl;
}
