import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/auth_logger.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository_impl.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Registers the shared auth & onboarding dependencies across the multi-step flow.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final firebaseAppsCount = Firebase.apps.length;
    if (!Get.isRegistered<SocialAuthService>() && firebaseAppsCount > 0) {
      Get.put<SocialAuthService>(
        FirebaseSocialAuthService(),
        permanent: true,
      );
    }
    final hasApiClient = Get.isRegistered<ApiClient>();
    final hasSocialAuth = Get.isRegistered<SocialAuthService>();
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => AuthRepositoryImpl(
          storageService: Get.find<StorageService>(),
          permissionService: Get.find<PermissionService>(),
          apiClient: hasApiClient ? Get.find<ApiClient>() : null,
          socialAuthService:
              hasSocialAuth ? Get.find<SocialAuthService>() : null,
        ),
      );
    }
    if (!Get.isRegistered<CurrentLocationService>()) {
      Get.put<CurrentLocationService>(
        CurrentLocationService(storageService: Get.find<StorageService>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<AuthController>()) {
      logAuth(
        'Binding',
        'Registering AuthController | hasApiClient=$hasApiClient, hasSocialAuth=$hasSocialAuth, firebaseApps=$firebaseAppsCount',
      );
      Get.put<AuthController>(
        AuthController(
          repository: Get.find<AuthRepository>(),
          currentLocationService: Get.find<CurrentLocationService>(),
          storageService: Get.find<StorageService>(),
        ),
      );
    }
  }
}
