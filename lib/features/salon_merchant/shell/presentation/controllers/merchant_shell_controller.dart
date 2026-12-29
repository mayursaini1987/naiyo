import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/push_notification_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';

/// Manages the active bottom navigation tab for the Salon Merchant module.
class MerchantShellController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final RxBool isRedirectingToRegistration = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<PushNotificationService>()) {
      Get.find<PushNotificationService>().syncTokenWithBackend();
    }
    if (!Get.isRegistered<StorageService>()) return;

    final storage = Get.find<StorageService>();
    if (storage.readString(AppConstants.keyUserRole) != 'merchant') return;

    final isUnderReview =
        storage.readBool(AppConstants.keyMerchantUnderReview) ?? false;
    final isRejected =
        storage.readBool(AppConstants.keyMerchantRejected) ?? false;
    final canOpenDashboard =
        !isRejected &&
        (isUnderReview ||
            (storage.readBool(AppConstants.keyOnboardingComplete) ?? false) ||
            MerchantRegistrationController.hasCompletedMandatoryDetails(
              storage,
            ));
    if (canOpenDashboard) {
      if (Get.isRegistered<AppointmentReminderService>()) {
        Get.find<AppointmentReminderService>().startMonitoring();
      }
      return;
    }

    isRedirectingToRegistration.value = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isClosed) Get.offAllNamed<void>(AppRoutes.merchantRegistration);
    });
  }

  void changeTab(int index) {
    currentIndex.value = index;
    if (index == 1 && Get.isRegistered<MerchantBookingsController>()) {
      Get.find<MerchantBookingsController>().loadBookings();
    }
  }
}
