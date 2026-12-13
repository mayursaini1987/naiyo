import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository_impl.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Registers the shared auth & onboarding dependencies across the multi-step flow.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<SocialAuthService>() && Firebase.apps.isNotEmpty) {
      Get.lazyPut<SocialAuthService>(FirebaseSocialAuthService.new);
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => AuthRepositoryImpl(
          storageService: Get.find<StorageService>(),
          permissionService: Get.find<PermissionService>(),
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
          socialAuthService: Get.isRegistered<SocialAuthService>()
              ? Get.find<SocialAuthService>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<AuthController>()) {
      Get.put<AuthController>(
        AuthController(repository: Get.find<AuthRepository>()),
      );
    }
  }
}
