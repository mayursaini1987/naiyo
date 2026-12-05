import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/splash/domain/entities/session_destination.dart';

/// Reads locally cached auth & role flags to determine startup destination.
abstract interface class SplashLocalDataSource {
  Future<SessionDestination> resolveDestination();
}

final class SplashLocalDataSourceImpl implements SplashLocalDataSource {
  const SplashLocalDataSourceImpl(this._storage);

  final StorageService _storage;

  @override
  Future<SessionDestination> resolveDestination() async {
    final token = _storage.readString(AppConstants.keyAuthToken);
    if (token == null || token.isEmpty) {
      return SessionDestination.welcome;
    }

    final role = _storage.readString(AppConstants.keyUserRole);
    final onboardingDone =
        _storage.readBool(AppConstants.keyOnboardingComplete) ?? false;

    if (role == 'salonOwner') {
      return onboardingDone
          ? SessionDestination.ownerDashboard
          : SessionDestination.ownerRegistration;
    }

    return onboardingDone
        ? SessionDestination.customerHome
        : SessionDestination.welcome;
  }
}
