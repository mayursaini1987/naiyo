import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_owner/bookings/data/repository/owner_bookings_repository.dart';
import 'package:naiyo/features/salon_owner/bookings/data/repository/owner_bookings_repository_impl.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/controllers/owner_bookings_controller.dart';

class OwnerBookingsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerBookingsRepository>()) {
      Get.lazyPut<OwnerBookingsRepository>(
        () => OwnerBookingsRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<OwnerBookingsController>()) {
      Get.lazyPut<OwnerBookingsController>(
        () => OwnerBookingsController(
          repository: Get.find<OwnerBookingsRepository>(),
        ),
      );
    }
  }
}
