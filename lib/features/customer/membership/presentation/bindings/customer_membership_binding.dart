import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/customer/membership/data/repository/customer_membership_repository.dart';
import 'package:naiyo/features/customer/membership/data/repository/customer_membership_repository_impl.dart';
import 'package:naiyo/features/customer/membership/presentation/controllers/customer_membership_controller.dart';

class CustomerMembershipBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerMembershipRepository>()) {
      Get.lazyPut<CustomerMembershipRepository>(
        () => CustomerMembershipRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
        fenix: true,
      );
    }
    Get.lazyPut<CustomerMembershipController>(
      () => CustomerMembershipController(
        repository: Get.find<CustomerMembershipRepository>(),
      ),
    );
  }
}
