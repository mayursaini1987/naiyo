import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/splash/data/datasources/splash_local_datasource.dart';
import 'package:naiyo/features/shared/splash/domain/entities/session_destination.dart';
import 'package:naiyo/features/shared/splash/domain/repositories/splash_repository.dart';

/// Repository implementation for startup session resolution.
final class SplashRepositoryImpl implements SplashRepository {
  const SplashRepositoryImpl(this._localDataSource);

  final SplashLocalDataSource _localDataSource;

  @override
  Future<Result<SessionDestination>> checkSessionStatus() async {
    try {
      final destination = await _localDataSource.resolveDestination();
      return Success(destination);
    } catch (e) {
      return CacheFailure('Failed to resolve startup session: $e').toResult();
    }
  }
}

extension on Failure {
  Result<T> toResult<T>() => ResultError<T>(this);
}
