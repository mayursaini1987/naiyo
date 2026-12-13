import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/customer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/customer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_bookings_controller.dart';

/// Registers dependencies across the Customer Booking, Bookings List, & QR Ticket flow.
class CustomerBookingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerBookingRepository>()) {
      Get.lazyPut<CustomerBookingRepository>(
        () => CustomerBookingRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<CustomerBookingController>()) {
      Get.lazyPut<CustomerBookingController>(
        () => CustomerBookingController(
          repository: Get.find<CustomerBookingRepository>(),
        ),
      );
    }
    if (!Get.isRegistered<CustomerBookingsController>()) {
      Get.lazyPut<CustomerBookingsController>(
        () => CustomerBookingsController(
          repository: Get.find<CustomerBookingRepository>(),
        ),
      );
    }
  }
}
