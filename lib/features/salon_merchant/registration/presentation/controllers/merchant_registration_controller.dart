import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository.dart';

/// GetX Controller managing the 24-hour Studio Verification tracker,
/// mandatory banner slider media uploads, Indian compliance KYC, and offered services.
class MerchantRegistrationController extends GetxController {
  MerchantRegistrationController({required this._repository});

  final MerchantRegistrationRepository _repository;

  final Rxn<StudioVerificationStatus> status = Rxn<StudioVerificationStatus>();
  final RxBool isLoading = false.obs;
  final RxBool isUploadingMedia = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadVerificationStatus();
  }

  Future<void> proceedToDashboard() async {
    if (Get.isRegistered<StorageService>()) {
      await Get.find<StorageService>().writeBool(
        AppConstants.keyOnboardingComplete,
        true,
      );
    }
    Get.offAllNamed(AppRoutes.merchantShell);
  }

  Future<void> loadVerificationStatus() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getVerificationStatus();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => status.value = loaded,
    );
  }

  Future<bool> saveSelectedServices(List<String> services) async {
    final current = status.value;
    if (current == null) return false;

    final result = await _repository.updateSelectedServices(services);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        status.value = current.copyWith(selectedServices: updated);
        ok = true;
        if (Get.isRegistered<MerchantDashboardController>()) {
          Get.find<MerchantDashboardController>().loadDashboard();
        }
      },
    );
    return ok;
  }

  Future<String?> uploadStudioMedia({
    required PickedStudioMedia media,
    required String mediaRole,
    String? categoryTag,
  }) async {
    isUploadingMedia.value = true;
    errorMessage.value = null;

    final result = await _repository.uploadStudioMedia(
      media: media,
      mediaRole: mediaRole,
      categoryTag: categoryTag,
    );

    isUploadingMedia.value = false;
    String? uploadedUrl;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (url) => uploadedUrl = url,
    );
    return uploadedUrl;
  }

  Future<bool> submitFullOnboarding(
    StudioOnboardingDetails details, {
    bool submitForVerification = true,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.submitFullOnboarding(
      details,
      submitForVerification: submitForVerification,
    );

    isLoading.value = false;
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        status.value = updated;
        ok = true;
        if (submitForVerification && Get.isRegistered<StorageService>()) {
          Get.find<StorageService>().writeBool(
            AppConstants.keyOnboardingComplete,
            true,
          );
        }
        if (Get.isRegistered<MerchantDashboardController>()) {
          Get.find<MerchantDashboardController>().loadDashboard();
        }
      },
    );
    return ok;
  }

  Future<bool> submitShopSetup({
    required String studioName,
    required String address,
    required String phoneNumber,
    required String gstNumber,
    required String panNumber,
    required String bankAccountMask,
    required bool photosUploaded,
    required bool hygieneSigned,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.submitShopSetup(
      studioName: studioName,
      address: address,
      phoneNumber: phoneNumber,
      gstNumber: gstNumber,
      panNumber: panNumber,
      bankAccountMask: bankAccountMask,
      photosUploaded: photosUploaded,
      hygieneSigned: hygieneSigned,
    );

    isLoading.value = false;
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        status.value = updated;
        ok = true;
        if (Get.isRegistered<MerchantDashboardController>()) {
          Get.find<MerchantDashboardController>().loadDashboard();
        }
      },
    );
    return ok;
  }
}
