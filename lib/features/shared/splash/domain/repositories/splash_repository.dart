import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/splash/domain/entities/session_destination.dart';

/// Contract for checking persisted session state on app launch.
abstract interface class SplashRepository {
  Future<Result<SessionDestination>> checkSessionStatus();
}
