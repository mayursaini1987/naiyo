import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/repository/owner_dashboard_repository.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/repository/owner_dashboard_repository_impl.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/controllers/owner_dashboard_controller.dart';

class OwnerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerDashboardRepository>()) {
      Get.lazyPut<OwnerDashboardRepository>(
        () => OwnerDashboardRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<OwnerDashboardController>()) {
      Get.lazyPut<OwnerDashboardController>(
        () => OwnerDashboardController(
          repository: Get.find<OwnerDashboardRepository>(),
        ),
      );
    }
  }
}
