import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/studio_verification_status.dart';

/// Contract for fetching 24h studio verification progress and editing offered services.
abstract interface class OwnerRegistrationRepository {
  Future<Result<StudioVerificationStatus>> getVerificationStatus();
  Future<Result<List<String>>> updateSelectedServices(List<String> services);
}
