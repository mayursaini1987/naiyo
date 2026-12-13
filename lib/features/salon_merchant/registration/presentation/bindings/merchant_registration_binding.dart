import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';

class MerchantRegistrationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MerchantRegistrationRepository>()) {
      Get.lazyPut<MerchantRegistrationRepository>(
        () => MerchantRegistrationRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<MerchantRegistrationController>()) {
      Get.lazyPut<MerchantRegistrationController>(
        () => MerchantRegistrationController(
          repository: Get.find<MerchantRegistrationRepository>(),
        ),
      );
    }
  }
}
