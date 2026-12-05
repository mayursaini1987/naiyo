import 'package:get/get.dart';
import 'package:naiyo/features/customer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/customer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_booking_controller.dart';

/// Registers dependencies across the Customer Booking & QR Ticket flow.
class CustomerBookingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerBookingRepository>()) {
      Get.lazyPut<CustomerBookingRepository>(CustomerBookingRepositoryImpl.new);
    }
    if (!Get.isRegistered<CustomerBookingController>()) {
      Get.lazyPut<CustomerBookingController>(
        () => CustomerBookingController(
          repository: Get.find<CustomerBookingRepository>(),
        ),
      );
    }
  }
}
