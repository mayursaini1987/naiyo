import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/auth_logger.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/services/remembered_credentials_storage.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Flushes active backend/social sessions and persisted local user data.
Future<void> flushSessionAndLocalData({
  StorageService? storage,
  ApiClient? apiClient,
  SocialAuthService? socialAuth,
  bool clearAllLocalStorage = true,
}) async {
  final token = storage?.readString(AppConstants.keyAuthToken)?.trim();
  final shouldCallApiLogout =
      apiClient != null &&
      (storage == null || (token != null && token.isNotEmpty));

  if (shouldCallApiLogout) {
    try {
      await apiClient.post(ApiEndpoints.authLogout);
    } catch (error) {
      logAuth(
        'Logout',
        'Backend logout warning (continuing local flush): $error',
      );
    }
  }

  if (socialAuth != null) {
    try {
      await socialAuth.signOut();
    } catch (error) {
      logAuth(
        'Logout',
        'Social signOut warning (continuing local flush): $error',
      );
    }
  }

  if (storage == null) return;

  if (clearAllLocalStorage) {
    await RememberedCredentialsStorage.clearStoragePreservingRemembered(
      storage,
    );
    return;
  }

  final userId = storage.readString(AppConstants.keyUserId)?.trim();
  await storage.remove(AppConstants.keyAuthToken);
  await storage.remove(AppConstants.keyUserId);
  await storage.remove(AppConstants.keyUserPhone);
  await storage.remove(AppConstants.keyUserRole);
  await storage.remove(AppConstants.keyUserName);
  await storage.remove(AppConstants.keyUserEmail);
  await storage.remove(AppConstants.keyUserLocation);
  await storage.remove(AppConstants.keyUserCurrentLocation);
  await storage.remove(AppConstants.keyUserLatitude);
  await storage.remove(AppConstants.keyUserLongitude);
  await storage.remove(AppConstants.keyUserGender);
  await storage.remove(AppConstants.keyUserAge);
  await storage.remove(AppConstants.keyUserPhoto);
  await storage.remove(AppConstants.keyOnboardingComplete);
  await storage.remove(AppConstants.keyMerchantUnderReview);
  await storage.remove(AppConstants.keyMerchantRejected);
  await storage.remove(AppConstants.keyMerchantMandatoryDetailsComplete);
  await storage.remove(
    '${AppConstants.keyMerchantMandatoryDetailsComplete}_session',
  );
  await storage.remove(AppConstants.keyMerchantOnboardingDraft);
  await storage.remove('${AppConstants.keyMerchantOnboardingDraft}_session');
  if (userId != null && userId.isNotEmpty) {
    await storage.remove(
      '${AppConstants.keyMerchantMandatoryDetailsComplete}_$userId',
    );
    await storage.remove('${AppConstants.keyMerchantOnboardingDraft}_$userId');
  }
}

/// Executes [signOutAction], flushes local storage/session state, and routes to Login.
Future<void> performLogoutAndResetSession({
  Future<Result<void>> Function()? signOutAction,
}) async {
  try {
    if (signOutAction != null) {
      await signOutAction();
    } else {
      await flushSessionAndLocalData(
        storage: Get.isRegistered<StorageService>()
            ? Get.find<StorageService>()
            : null,
        apiClient: Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null,
        socialAuth: Get.isRegistered<SocialAuthService>()
            ? Get.find<SocialAuthService>()
            : null,
      );
    }
  } catch (error) {
    logAuth('Logout', 'Sign-out action warning (continuing flush): $error');
  }

  if (Get.isRegistered<StorageService>()) {
    await RememberedCredentialsStorage.clearStoragePreservingRemembered(
      Get.find<StorageService>(),
    );
  }
  if (Get.isRegistered<AppointmentReminderService>()) {
    Get.find<AppointmentReminderService>().clearSession();
  }
  if (Get.isRegistered<CurrentLocationService>()) {
    Get.find<CurrentLocationService>().clearSessionMemory();
  }
  if (Get.isRegistered<AuthController>()) {
    Get.delete<AuthController>(force: true);
  }
  if (Get.isRegistered<AuthRepository>()) {
    Get.delete<AuthRepository>(force: true);
  }
  logAuth('Logout', 'Session and local data flushed -> ${AppRoutes.login}');
  Get.offAllNamed<void>(AppRoutes.login);
}
