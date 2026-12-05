import 'package:naiyo/features/customer/home/data/models/promo_offer_model.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/customer/home/domain/entities/home_feed.dart';

class HomeFeedModel extends HomeFeed {
  const HomeFeedModel({
    required super.currentLocation,
    required super.openStudiosCount,
    required super.featuredOffer,
    required super.studios,
  });

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) {
    final studiosJson = json['studios'] as List<dynamic>? ?? [];
    return HomeFeedModel(
      currentLocation: json['current_location'] as String? ?? '',
      openStudiosCount: (json['open_studios_count'] as num?)?.toInt() ?? 0,
      featuredOffer: PromoOfferModel.fromJson(
        json['featured_offer'] as Map<String, dynamic>? ?? {},
      ),
      studios: studiosJson
          .whereType<Map<String, dynamic>>()
          .map(SalonStudioModel.fromJson)
          .toList(),
    );
  }
}
