import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/customer/profile/data/repository/customer_profile_repository.dart';
import 'package:naiyo/features/customer/profile/data/repository/customer_profile_repository_impl.dart';
import 'package:naiyo/features/customer/profile/presentation/controllers/customer_profile_controller.dart';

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
