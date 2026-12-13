import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/repository/merchant_dashboard_repository.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/repository/merchant_dashboard_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';

class MerchantDashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MerchantDashboardRepository>()) {
      Get.lazyPut<MerchantDashboardRepository>(
        () => MerchantDashboardRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<MerchantDashboardController>()) {
      Get.lazyPut<MerchantDashboardController>(
        () => MerchantDashboardController(
          repository: Get.find<MerchantDashboardRepository>(),
        ),
      );
    }
  }
}
