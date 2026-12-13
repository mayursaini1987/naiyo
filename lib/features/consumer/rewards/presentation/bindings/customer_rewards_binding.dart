import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/consumer/rewards/data/repository/customer_rewards_repository.dart';
import 'package:naiyo/features/consumer/rewards/data/repository/customer_rewards_repository_impl.dart';
import 'package:naiyo/features/consumer/rewards/presentation/controllers/customer_rewards_controller.dart';

class CustomerRewardsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerRewardsRepository>()) {
      Get.lazyPut<CustomerRewardsRepository>(
        () => CustomerRewardsRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<CustomerRewardsController>()) {
      Get.lazyPut<CustomerRewardsController>(
        () => CustomerRewardsController(
          repository: Get.find<CustomerRewardsRepository>(),
        ),
      );
    }
  }
}
