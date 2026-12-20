import 'dart:convert';

import 'package:flutter/widgets.dart';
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
  final Rxn<StudioOnboardingDetails> localDraftDetails =
      Rxn<StudioOnboardingDetails>();
  final RxBool isLoading = false.obs;
  final RxBool isUploadingMedia = false.obs;
  final RxnString errorMessage = RxnString();

  bool _allowViewWhenComplete = false;
  bool _hasReturnedFromSetup = false;
  bool _hasRedirectedToDashboard = false;

  /// Returns the per-user storage key for saving incomplete Studio & KYC drafts.
  static String localDraftStorageKey(StorageService storage) {
    final userId = storage.readString(AppConstants.keyUserId)?.trim();
    final ownerKey = userId == null || userId.isEmpty ? 'session' : userId;
    return '${AppConstants.keyMerchantOnboardingDraft}_$ownerKey';
  }

  /// Parses any locally persisted [StudioOnboardingDetails] draft from storage.
  static StudioOnboardingDetails? readLocalDraft(StorageService storage) {
    final rawDraft = storage.readString(localDraftStorageKey(storage));
    if (rawDraft == null || rawDraft.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(rawDraft);
      if (decoded is Map && decoded['details'] is Map) {
        return StudioOnboardingDetails.fromJson(
          Map<String, dynamic>.from(decoded['details'] as Map),
        );
      }
    } catch (_) {
      // Ignore unreadable local drafts and fall back to server status.
    }
    return null;
  }

  /// Active onboarding details preferring unsaved local drafts over server state.
  StudioOnboardingDetails? get effectiveOnboardingDetails =>
      localDraftDetails.value ?? status.value?.onboardingDetails;

  /// Whether this screen was intentionally opened from Settings/Dashboard to view or edit.
  bool get allowViewWhenComplete => _allowViewWhenComplete;

  /// True when all mandatory studio, banner, tax, bank, and KYC details are complete.
  bool get areAllDetailsFilled {
    final details = effectiveOnboardingDetails;
    if (details != null) {
      return details.areAllMandatoryDetailsComplete;
    }
    final currentStatus = status.value;
    return currentStatus != null &&
        currentStatus.currentStep >= currentStatus.totalSteps;
  }

  /// True when this screen should auto-skip straight to the Dashboard on initial entry.
  bool get shouldSkipToDashboard {
    if (_allowViewWhenComplete ||
        _hasReturnedFromSetup ||
        _hasRedirectedToDashboard) {
      return false;
    }
    if (areAllDetailsFilled) {
      return true;
    }
    if (Get.isRegistered<StorageService>()) {
      return Get.find<StorageService>().readBool(
            AppConstants.keyOnboardingComplete,
          ) ??
          false;
    }
    return false;
  }

  /// Friendly header greeting showing the signed-in owner's first name when known.
  String get ownerWelcomeSubtitle {
    final storedName = Get.isRegistered<StorageService>()
        ? Get.find<StorageService>().readString(AppConstants.keyUserName)
        : null;
    final rawName = (storedName ?? '').trim().isNotEmpty
        ? storedName!.trim()
        : (effectiveOnboardingDetails?.ownerKyc.signatoryName.trim() ?? '');
    if (rawName.isEmpty) {
      return 'Welcome · Salon Partner';
    }
    final firstName = rawName.split(RegExp(r'\s+')).first;
    return 'Welcome, $firstName · Salon Partner';
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    _allowViewWhenComplete =
        args is Map && (args['fromSettings'] == true || args['allowEdit'] == true);
    refreshLocalDraft();
    loadVerificationStatus();
  }

  /// Marks that the user opened the 5-tab setup flow from this screen so the
  /// overview stays visible with the Continue CTA upon returning.
  void markReturnedFromSetup() {
    _hasReturnedFromSetup = true;
    refreshLocalDraft();
  }

  /// Reloads any saved local draft from storage so the overview stays in sync.
  void refreshLocalDraft() {
    if (!Get.isRegistered<StorageService>()) {
      localDraftDetails.value = null;
      return;
    }
    localDraftDetails.value = readLocalDraft(Get.find<StorageService>());
  }

  Future<void> proceedToDashboard() async {
    _hasRedirectedToDashboard = true;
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
      onSuccess: (loaded) {
        status.value = loaded;
        if (shouldSkipToDashboard) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!isClosed && shouldSkipToDashboard) {
              proceedToDashboard();
            }
          });
        }
      },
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
        localDraftDetails.value = submitForVerification ? null : details;
        ok = true;
        if (submitForVerification &&
            details.areAllMandatoryDetailsComplete &&
            Get.isRegistered<StorageService>()) {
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
