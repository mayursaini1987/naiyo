import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository_impl.dart';
import 'package:naiyo/features/consumer/profile/presentation/controllers/customer_profile_controller.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';

class CustomerProfileBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerProfileRepository>()) {
      Get.lazyPut<CustomerProfileRepository>(
        () => CustomerProfileRepositoryImpl(
          Get.find<StorageService>(),
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
          socialAuthService: Get.isRegistered<SocialAuthService>()
              ? Get.find<SocialAuthService>()
              : null,
        ),
        fenix: true,
      );
    }
    Get.lazyPut<CustomerProfileController>(
      () => CustomerProfileController(
        repository: Get.find<CustomerProfileRepository>(),
      ),
    );
  }
}
