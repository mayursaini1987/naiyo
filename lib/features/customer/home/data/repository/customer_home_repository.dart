import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/home/data/models/home_feed.dart';
import 'package:naiyo/features/customer/home/data/models/location_suggestion.dart';

/// Repository contract for Customer Home discovery, offers, and search suggestions.
abstract interface class CustomerHomeRepository {
  Future<Result<HomeFeed>> getHomeFeed({String? location});
  Future<Result<List<String>>> getSearchSuggestions(String query);
  Future<Result<List<LocationSuggestion>>> searchLocations(String query);
  Future<Result<LocationSuggestion>> getCurrentLocation();
}
