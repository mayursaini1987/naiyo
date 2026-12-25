import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';

/// Contract for fetching 24h studio verification progress, uploading salon media/KYC,
/// submitting onboarding details, and editing offered services.
abstract interface class MerchantRegistrationRepository {
  Future<Result<StudioVerificationStatus>> getVerificationStatus();
  Future<Result<List<String>>> updateSelectedServices(List<String> serviceIds);
  Future<Result<String>> uploadStudioMedia({
    required PickedStudioMedia media,
    required String mediaRole,
    String? categoryTag,
  });
  Future<Result<StudioVerificationStatus>> submitFullOnboarding(
    StudioOnboardingDetails details, {
    bool submitForVerification = true,
  });
  Future<Result<StudioVerificationStatus>> submitShopSetup({
    required String studioName,
    required String address,
    required String phoneNumber,
    required String gstNumber,
    required String panNumber,
    required String bankAccountMask,
    required bool photosUploaded,
    required bool hygieneSigned,
  });
}
