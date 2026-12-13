import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';

class MerchantBookingsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MerchantBookingsRepository>()) {
      Get.lazyPut<MerchantBookingsRepository>(
        () => MerchantBookingsRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<MerchantBookingsController>()) {
      Get.lazyPut<MerchantBookingsController>(
        () => MerchantBookingsController(
          repository: Get.find<MerchantBookingsRepository>(),
        ),
      );
    }
  }
}
