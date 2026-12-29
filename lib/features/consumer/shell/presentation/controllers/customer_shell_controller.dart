import 'package:get/get.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/push_notification_service.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';

/// Manages the active bottom navigation tab for the Consumer module.
class CustomerShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<PushNotificationService>()) {
      Get.find<PushNotificationService>().syncTokenWithBackend();
    }
    if (Get.isRegistered<AppointmentReminderService>()) {
      Get.find<AppointmentReminderService>().startMonitoring();
    }
    final args = Get.arguments;
    if (args is Map && args['tabIndex'] is int) {
      final index = args['tabIndex'] as int;
      if (index >= 0 && index <= 3) {
        currentIndex.value = index;
      }
    }
  }

  void changeTab(int index) {
    currentIndex.value = index;
    if (index == 2 && Get.isRegistered<CustomerBookingsController>()) {
      Get.find<CustomerBookingsController>().loadBookings();
    }
  }
}
