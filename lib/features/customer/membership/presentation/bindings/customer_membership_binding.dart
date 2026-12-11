import 'package:get/get.dart';
import 'package:naiyo/features/customer/membership/data/repository/customer_membership_repository.dart';
import 'package:naiyo/features/customer/membership/data/repository/customer_membership_repository_impl.dart';
import 'package:naiyo/features/customer/membership/presentation/controllers/customer_membership_controller.dart';

class CustomerMembershipBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerMembershipRepository>()) {
      Get.lazyPut<CustomerMembershipRepository>(
        CustomerMembershipRepositoryImpl.new,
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
