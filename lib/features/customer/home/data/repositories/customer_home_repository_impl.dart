import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/home/data/datasources/customer_home_remote_datasource.dart';
import 'package:naiyo/features/customer/home/domain/entities/home_feed.dart';
import 'package:naiyo/features/customer/home/domain/repositories/customer_home_repository.dart';

final class CustomerHomeRepositoryImpl implements CustomerHomeRepository {
  const CustomerHomeRepositoryImpl(this._remoteDataSource);

  final CustomerHomeRemoteDataSource _remoteDataSource;

  @override
  Future<Result<HomeFeed>> getHomeFeed({String? location}) async {
    try {
      final feed = await _remoteDataSource.fetchHomeFeed(location: location);
      return Success(feed);
    } catch (e) {
      return ResultError(ServerFailure('Failed to load nearby studios: $e'));
    }
  }

  @override
  Future<Result<List<String>>> getSearchSuggestions(String query) async {
    try {
      final suggestions = await _remoteDataSource.fetchSearchSuggestions(query);
      return Success(suggestions);
    } catch (e) {
      return ResultError(ServerFailure('Failed to fetch suggestions: $e'));
    }
  }
}
