import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/session_cleanup_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';
import 'package:naiyo/features/shared/service_catalog/data/service_catalog_provider.dart';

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
  bool _isSigningOut = false;

  /// Returns the per-user storage key for saving incomplete Studio & KYC drafts.
  static String localDraftStorageKey(StorageService storage) {
    final userId = storage.readString(AppConstants.keyUserId)?.trim();
    final ownerKey = userId == null || userId.isEmpty ? 'session' : userId;
    return '${AppConstants.keyMerchantOnboardingDraft}_$ownerKey';
  }

  /// Returns the per-user key for the completion state validated by this flow.
  static String mandatoryDetailsCompleteStorageKey(StorageService storage) {
    final userId = storage.readString(AppConstants.keyUserId)?.trim();
    final ownerKey = userId == null || userId.isEmpty ? 'session' : userId;
    return '${AppConstants.keyMerchantMandatoryDetailsComplete}_$ownerKey';
  }

  /// Checks merchant completion without trusting the generic profile flag.
  static bool hasCompletedMandatoryDetails(StorageService storage) {
    final localDraft = readLocalDraft(storage);
    if (localDraft != null) return localDraft.areAllMandatoryDetailsComplete;
    return storage.readBool(mandatoryDetailsCompleteStorageKey(storage)) ??
        false;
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

  /// Active onboarding details preferring unsaved local drafts over server state
  /// while preserving authoritative server-side document review locks.
  StudioOnboardingDetails? get effectiveOnboardingDetails {
    final draft = localDraftDetails.value;
    final server = status.value?.onboardingDetails;
    if (draft == null) return server;
    if (server == null || server.documentReviews.isEmpty) return draft;
    return draft.copyWith(documentReviews: server.documentReviews);
  }

  /// Whether this screen was intentionally opened from Settings/Dashboard to view or edit.
  bool get allowViewWhenComplete => _allowViewWhenComplete;

  /// True while the studio is awaiting admin verification.
  bool get isUnderReview {
    final currentStatus = status.value;
    if (currentStatus != null) return currentStatus.isUnderReview;
    if (!Get.isRegistered<StorageService>()) return false;
    return Get.find<StorageService>().readBool(
          AppConstants.keyMerchantUnderReview,
        ) ??
        false;
  }

  /// True when admin requested re-upload of one or more declined documents.
  bool get isRejected {
    final currentStatus = status.value;
    if (currentStatus != null) return currentStatus.hasDeclinedDocuments;
    if (!Get.isRegistered<StorageService>()) return false;
    return Get.find<StorageService>().readBool(
          AppConstants.keyMerchantRejected,
        ) ??
        false;
  }

  /// True when all mandatory studio, banner, tax, bank, and KYC details are complete.
  bool get areAllDetailsFilled {
    final details = effectiveOnboardingDetails;
    if (details != null) {
      return details.areAllMandatoryDetailsComplete;
    }
    final currentStatus = status.value;
    if (currentStatus != null &&
        currentStatus.currentStep >= currentStatus.totalSteps) {
      return true;
    }
    return Get.isRegistered<StorageService>() &&
        hasCompletedMandatoryDetails(Get.find<StorageService>());
  }

  /// True when this screen should auto-skip straight to the Dashboard on initial entry.
  bool get shouldSkipToDashboard {
    if (_allowViewWhenComplete ||
        _hasReturnedFromSetup ||
        _hasRedirectedToDashboard ||
        isUnderReview ||
        isRejected) {
      return false;
    }
    return areAllDetailsFilled;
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
        args is Map &&
        (args['fromSettings'] == true || args['allowEdit'] == true);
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
    if (isUnderReview || isRejected || !areAllDetailsFilled) {
      if (Get.isRegistered<StorageService>()) {
        await Get.find<StorageService>().writeBool(
          AppConstants.keyOnboardingComplete,
          false,
        );
      }
      return;
    }
    _hasRedirectedToDashboard = true;
    if (Get.isRegistered<StorageService>()) {
      final storage = Get.find<StorageService>();
      await storage.writeBool(AppConstants.keyOnboardingComplete, true);
      await storage.writeBool(
        mandatoryDetailsCompleteStorageKey(storage),
        true,
      );
    }
    Get.offAllNamed(AppRoutes.merchantShell);
  }

  Future<void> signOut() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    try {
      await performLogoutAndResetSession();
    } finally {
      _isSigningOut = false;
    }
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
        if (Get.isRegistered<StorageService>()) {
          final storage = Get.find<StorageService>();
          unawaited(
            storage.writeBool(
              AppConstants.keyMerchantUnderReview,
              loaded.isUnderReview,
            ),
          );
          unawaited(
            storage.writeBool(
              AppConstants.keyMerchantRejected,
              loaded.hasDeclinedDocuments,
            ),
          );
        }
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

  Future<List<ServiceCatalogCategory>> loadServiceCatalog() async {
    final repository = _repository;
    if (repository is! ServiceCatalogProvider) {
      return <ServiceCatalogCategory>[];
    }
    final result =
        await (repository as ServiceCatalogProvider).getServiceCatalog();
    return result.fold(
      onFailure: (_) => <ServiceCatalogCategory>[],
      onSuccess: (catalog) => catalog.categories,
    );
  }

  Future<bool> saveSelectedServices(List<String> serviceIds) async {
    final current = status.value;
    if (current == null) return false;

    final result = await _repository.updateSelectedServices(serviceIds);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        status.value = current.copyWith(
          selectedServices: updated,
          selectedServiceIds: serviceIds,
        );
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
        localDraftDetails.value = details;
        ok = true;
        if (Get.isRegistered<MerchantDashboardController>()) {
          Get.find<MerchantDashboardController>().loadDashboard();
        }
      },
    );
    if (ok &&
        submitForVerification &&
        details.areAllMandatoryDetailsComplete &&
        Get.isRegistered<StorageService>()) {
      final storage = Get.find<StorageService>();
      await storage.writeBool(
        AppConstants.keyMerchantUnderReview,
        status.value?.isUnderReview ?? true,
      );
      await storage.writeBool(
        AppConstants.keyMerchantRejected,
        status.value?.hasDeclinedDocuments ?? false,
      );
      await storage.writeBool(AppConstants.keyOnboardingComplete, true);
      await storage.writeBool(
        mandatoryDetailsCompleteStorageKey(storage),
        true,
      );
    }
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
    if (ok && Get.isRegistered<StorageService>()) {
      await Get.find<StorageService>().writeBool(
        AppConstants.keyMerchantUnderReview,
        status.value?.isUnderReview ?? false,
      );
    }
    return ok;
  }
}
