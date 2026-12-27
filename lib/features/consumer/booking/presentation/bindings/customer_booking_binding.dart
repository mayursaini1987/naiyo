import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';

/// Registers dependencies across the Consumer Booking, Bookings List, & QR Ticket flow.
class CustomerBookingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingRequestStore>()) {
      Get.put<BookingRequestStore>(BookingRequestStore(), permanent: true);
    }
    if (!Get.isRegistered<CustomerBookingRepository>()) {
      Get.lazyPut<CustomerBookingRepository>(
        () => CustomerBookingRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
          requestStore: Get.find<BookingRequestStore>(),
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<CustomerBookingController>()) {
      Get.lazyPut<CustomerBookingController>(
        () => CustomerBookingController(
          repository: Get.find<CustomerBookingRepository>(),
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<CustomerBookingsController>()) {
      Get.lazyPut<CustomerBookingsController>(
        () => CustomerBookingsController(
          repository: Get.find<CustomerBookingRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
