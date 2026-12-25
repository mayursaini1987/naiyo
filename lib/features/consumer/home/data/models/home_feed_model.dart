import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed.dart';
import 'package:naiyo/features/consumer/home/data/models/promo_offer_model.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';

class HomeFeedModel extends HomeFeed {
  const HomeFeedModel({
    required super.currentLocation,
    required super.openStudiosCount,
    required super.featuredOffer,
    required super.studios,
    super.offers,
  });

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) {
    final studiosMaps = coerceApiMapList(
      json['studios'] ?? json['salons'] ?? json['items'] ?? json['results'],
    );
    final rawOffer = json['featuredOffer'] ?? json['featured_offer'];
    final offerMap = rawOffer is Map
        ? Map<String, dynamic>.from(rawOffer)
        : const <String, dynamic>{};
    final offerMaps = coerceApiMapList(json['offers']);

    return HomeFeedModel(
      currentLocation: parseJsonString(
        json['currentLocation'] ?? json['current_location'],
      ),
      openStudiosCount: parseJsonInt(
        json['openStudiosCount'] ?? json['open_studios_count'],
      ),
      featuredOffer: PromoOfferModel.fromJson(offerMap),
      offers: offerMaps.map(PromoOfferModel.fromJson).toList(),
      studios: studiosMaps.map(SalonStudioModel.fromJson).toList(),
    );
  }
}
