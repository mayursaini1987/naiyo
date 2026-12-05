import 'package:naiyo/features/customer/home/data/models/home_feed_model.dart';
import 'package:naiyo/features/customer/home/data/models/promo_offer_model.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/customer/home/domain/entities/studio_category.dart';

/// Remote API contract for Customer Home discovery data.
abstract interface class CustomerHomeRemoteDataSource {
  Future<HomeFeedModel> fetchHomeFeed({String? location});
  Future<List<String>> fetchSearchSuggestions(String query);
}

/// Seeded remote data source for Customer Home (ready to swap with HTTP client).
final class CustomerHomeRemoteDataSourceImpl
    implements CustomerHomeRemoteDataSource {
  static const List<SalonStudioModel> _studios = [
    SalonStudioModel(
      id: 'studio_maison_noir',
      name: 'Maison Noir Grooming',
      isVerified: true,
      rating: 4.9,
      distanceMiles: 0.4,
      nextSlot: '4:30 PM',
      startingPrice: 38,
      categories: [
        StudioCategory.haircutAndFade,
        StudioCategory.beardRitual,
        StudioCategory.hotTowel,
      ],
    ),
    SalonStudioModel(
      id: 'studio_atelier_lumiere',
      name: 'Atelier Lumière',
      isVerified: false,
      rating: 4.8,
      distanceMiles: 0.7,
      nextSlot: '5:15 PM',
      startingPrice: 45,
      categories: [
        StudioCategory.haircutAndFade,
        StudioCategory.hotTowel,
      ],
    ),
    SalonStudioModel(
      id: 'studio_kronos_barber',
      name: 'Kronos Beard & Blade',
      isVerified: true,
      rating: 4.7,
      distanceMiles: 1.1,
      nextSlot: '5:45 PM',
      startingPrice: 32,
      categories: [
        StudioCategory.beardRitual,
        StudioCategory.hotTowel,
      ],
    ),
  ];

  static const List<String> _suggestionCorpus = [
    'Maison Noir Grooming',
    'Atelier Lumière',
    'Kronos Beard & Blade',
    'Skin Fade & Lineup',
    'Beard Ritual',
    'Hot Towel Shave',
    'Classic Scissor Cut',
  ];

  @override
  Future<HomeFeedModel> fetchHomeFeed({String? location}) async {
    return HomeFeedModel(
      currentLocation: location ?? 'SoHo, New York',
      openStudiosCount: 12,
      featuredOffer: const PromoOfferModel(
        id: 'offer_naiyo15',
        eyebrow: 'First Visit Privilege',
        title: 'Complimentary\nHot Towel Ritual',
        subtitle: 'Upfront pricing ·\nZero hidden fees',
        promoCode: 'NAIYO15',
      ),
      studios: _studios,
    );
  }

  @override
  Future<List<String>> fetchSearchSuggestions(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    return _suggestionCorpus
        .where((item) => item.toLowerCase().contains(normalized))
        .take(5)
        .toList();
  }
}
