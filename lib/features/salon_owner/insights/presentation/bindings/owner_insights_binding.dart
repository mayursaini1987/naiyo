import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/insights/data/repository/owner_insights_repository.dart';
import 'package:naiyo/features/salon_owner/insights/data/repository/owner_insights_repository_impl.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/controllers/owner_insights_controller.dart';

class OwnerInsightsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerInsightsRepository>()) {
      Get.lazyPut<OwnerInsightsRepository>(OwnerInsightsRepositoryImpl.new);
    }
    if (!Get.isRegistered<OwnerInsightsController>()) {
      Get.lazyPut<OwnerInsightsController>(
        () => OwnerInsightsController(
          repository: Get.find<OwnerInsightsRepository>(),
        ),
      );
    }
  }
}
