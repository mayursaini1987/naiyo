import 'package:naiyo/features/consumer/home/data/models/promo_offer.dart';

/// Audience filters shown above the admin-managed offers carousel on Home.
enum OfferAudience {
  all('All'),
  global('Global'),
  nearby('Nearby'),
  personal('Personal');

  const OfferAudience(this.label);

  final String label;

  /// Whether [offer] belongs to this audience segment.
  bool matches(PromoOffer offer) {
    return switch (this) {
      OfferAudience.all => true,
      OfferAudience.global => offer.isGlobal,
      OfferAudience.nearby => !offer.isGlobal && !offer.isPersonal,
      OfferAudience.personal => offer.isPersonal,
    };
  }
}
