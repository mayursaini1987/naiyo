import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/home/domain/entities/home_feed.dart';

/// Repository contract for Customer Home discovery, offers, and search suggestions.
abstract interface class CustomerHomeRepository {
  Future<Result<HomeFeed>> getHomeFeed({String? location});
  Future<Result<List<String>>> getSearchSuggestions(String query);
}
