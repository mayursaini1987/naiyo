import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_owner/registration/data/repository/owner_registration_repository.dart';
import 'package:naiyo/features/salon_owner/registration/data/repository/owner_registration_repository_impl.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/controllers/owner_registration_controller.dart';

class OwnerRegistrationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerRegistrationRepository>()) {
      Get.lazyPut<OwnerRegistrationRepository>(
        () => OwnerRegistrationRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<OwnerRegistrationController>()) {
      Get.lazyPut<OwnerRegistrationController>(
        () => OwnerRegistrationController(
          repository: Get.find<OwnerRegistrationRepository>(),
        ),
      );
    }
  }
}
