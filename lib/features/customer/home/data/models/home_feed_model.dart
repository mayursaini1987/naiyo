import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/customer/home/data/models/home_feed.dart';
import 'package:naiyo/features/customer/home/data/models/promo_offer_model.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio_model.dart';

class HomeFeedModel extends HomeFeed {
  const HomeFeedModel({
    required super.currentLocation,
    required super.openStudiosCount,
    required super.featuredOffer,
    required super.studios,
  });

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) {
    final studiosJson = json['studios'] as List<dynamic>? ?? [];
    final rawOffer = json['featuredOffer'] ?? json['featured_offer'];
    final offerMap = rawOffer is Map
        ? Map<String, dynamic>.from(rawOffer)
        : const <String, dynamic>{};

    return HomeFeedModel(
      currentLocation: parseJsonString(
        json['currentLocation'] ?? json['current_location'],
      ),
      openStudiosCount: parseJsonInt(
        json['openStudiosCount'] ?? json['open_studios_count'],
      ),
      featuredOffer: PromoOfferModel.fromJson(offerMap),
      studios: studiosJson
          .whereType<Map<dynamic, dynamic>>()
          .map((item) => SalonStudioModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}
