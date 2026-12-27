import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_details.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_review.dart';

/// Repository contract for Consumer Home discovery, offers, studio details, and search suggestions.
abstract interface class CustomerHomeRepository {
  Future<Result<HomeFeed>> getHomeFeed({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  });
  Future<Result<List<SalonStudio>>> getStudios({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  });
  Future<Result<StudioDetails>> getStudioDetails(String studioId);
  Future<Result<StudioReview>> submitStudioReview({
    required String studioId,
    required int rating,
    required String comment,
  });
  Future<Result<List<String>>> getSearchSuggestions(String query);
  Future<Result<List<LocationSuggestion>>> searchLocations(String query);
  Future<Result<LocationCoordinates>> resolveLocationCoordinates(
    LocationSuggestion suggestion,
  );
  Future<Result<LocationSuggestion>> getCurrentLocation();
}
