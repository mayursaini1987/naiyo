import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/splash/data/models/session_destination.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository.dart';

/// Repository implementation resolving startup destination from local storage.
final class SplashRepositoryImpl implements SplashRepository {
  const SplashRepositoryImpl(this._storage);

  final StorageService _storage;

  @override
  Future<Result<SessionDestination>> checkSessionStatus() async {
    try {
      final token = _storage.readString(AppConstants.keyAuthToken);
      if (token == null || token.isEmpty) {
        return const Success(SessionDestination.landing);
      }

      final role = _storage.readString(AppConstants.keyUserRole);
      final onboardingDone =
          _storage.readBool(AppConstants.keyOnboardingComplete) ?? false;

      if (role == 'merchant') {
        return Success(
          onboardingDone
              ? SessionDestination.merchantDashboard
              : SessionDestination.merchantRegistration,
        );
      }

      return Success(
        onboardingDone
            ? SessionDestination.customerHome
            : SessionDestination.login,
      );
    } catch (e) {
      return ResultError(
        CacheFailure('Failed to resolve startup session: $e'),
      );
    }
  }
}
