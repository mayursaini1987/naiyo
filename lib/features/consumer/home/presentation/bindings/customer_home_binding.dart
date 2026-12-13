import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository_impl.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';

/// Registers dependencies for the Consumer Home discovery feature.
class CustomerHomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerHomeRepository>()) {
      Get.lazyPut<CustomerHomeRepository>(
        () => CustomerHomeRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<CustomerHomeController>()) {
      Get.lazyPut<CustomerHomeController>(
        () => CustomerHomeController(
          repository: Get.find<CustomerHomeRepository>(),
        ),
      );
    }
  }
}
