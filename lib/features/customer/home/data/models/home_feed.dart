import 'package:naiyo/features/customer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio.dart';

/// Aggregate feed returned for the Customer Home discovery page.
class HomeFeed {
  const HomeFeed({
    required this.currentLocation,
    required this.openStudiosCount,
    required this.featuredOffer,
    required this.studios,
  });

  final String currentLocation;
  final int openStudiosCount;
  final PromoOffer featuredOffer;
  final List<SalonStudio> studios;
}
