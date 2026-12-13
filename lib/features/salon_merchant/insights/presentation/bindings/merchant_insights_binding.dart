import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_merchant/insights/data/repository/merchant_insights_repository.dart';
import 'package:naiyo/features/salon_merchant/insights/data/repository/merchant_insights_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/controllers/merchant_insights_controller.dart';

class MerchantInsightsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MerchantInsightsRepository>()) {
      Get.lazyPut<MerchantInsightsRepository>(
        () => MerchantInsightsRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<MerchantInsightsController>()) {
      Get.lazyPut<MerchantInsightsController>(
        () => MerchantInsightsController(
          repository: Get.find<MerchantInsightsRepository>(),
        ),
      );
    }
  }
}
