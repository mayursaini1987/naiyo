import 'package:naiyo/features/consumer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';

/// Aggregate feed returned for the Consumer Home discovery page.
class HomeFeed {
  const HomeFeed({
    required this.currentLocation,
    required this.openStudiosCount,
    required this.featuredOffer,
    required this.studios,
    this.offers = const [],
  });

  final String currentLocation;
  final int openStudiosCount;
  final PromoOffer featuredOffer;
  final List<PromoOffer> offers;
  final List<SalonStudio> studios;
}
