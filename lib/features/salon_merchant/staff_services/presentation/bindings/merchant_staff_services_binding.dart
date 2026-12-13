import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/controllers/merchant_staff_services_controller.dart';

class MerchantStaffServicesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MerchantStaffServicesRepository>()) {
      Get.lazyPut<MerchantStaffServicesRepository>(
        () => MerchantStaffServicesRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<MerchantStaffServicesController>()) {
      Get.lazyPut<MerchantStaffServicesController>(
        () => MerchantStaffServicesController(
          repository: Get.find<MerchantStaffServicesRepository>(),
        ),
      );
    }
  }
}
