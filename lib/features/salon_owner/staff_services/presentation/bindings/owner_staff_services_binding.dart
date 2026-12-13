import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_owner/staff_services/data/repository/owner_staff_services_repository.dart';
import 'package:naiyo/features/salon_owner/staff_services/data/repository/owner_staff_services_repository_impl.dart';
import 'package:naiyo/features/salon_owner/staff_services/presentation/controllers/owner_staff_services_controller.dart';

class OwnerStaffServicesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerStaffServicesRepository>()) {
      Get.lazyPut<OwnerStaffServicesRepository>(
        () => OwnerStaffServicesRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<OwnerStaffServicesController>()) {
      Get.lazyPut<OwnerStaffServicesController>(
        () => OwnerStaffServicesController(
          repository: Get.find<OwnerStaffServicesRepository>(),
        ),
      );
    }
  }
}
