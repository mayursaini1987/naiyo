import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/dio_api_client.dart';
import 'package:naiyo/core/services/appointment_notification_scheduler.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/booking_request_overlay_service.dart';
import 'package:naiyo/core/services/booking_request_popup_coordinator.dart';
import 'package:naiyo/core/services/booking_request_sound_service.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/push_notification_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';

/// Registers app-wide singleton dependencies at startup.
class InitialBinding extends Bindings {
  static bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void dependencies() {
    if (!Get.isRegistered<StorageService>()) {
      Get.put<StorageService>(InMemoryStorageService(), permanent: true);
    }
    final storage = Get.find<StorageService>();
    if (!Get.isRegistered<PermissionService>()) {
      Get.put<PermissionService>(
        DefaultPermissionService(
          storageService: storage,
          skipPlatformChannel: _isWidgetTestBinding,
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<CurrentLocationService>()) {
      Get.put<CurrentLocationService>(
        CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: _isWidgetTestBinding,
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ProfilePhotoPickerService>()) {
      Get.put<ProfilePhotoPickerService>(
        DefaultProfilePhotoPickerService(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<StudioMediaPickerService>()) {
      Get.put<StudioMediaPickerService>(
        DefaultStudioMediaPickerService(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<BookingRequestStore>()) {
      Get.put<BookingRequestStore>(
        BookingRequestStore(),
        permanent: true,
      );
    }
    // Skip auto-registering live HTTP transport inside widget tests unless a test injects one.
    if (!Get.isRegistered<ApiClient>() && !_isWidgetTestBinding) {
      Get.put<ApiClient>(
        DioApiClient(
          storageService: storage,
          enableLogging: true,
        ),
        permanent: true,
      );
    }
    final localNotifications = _isWidgetTestBinding
        ? null
        : FlutterLocalNotificationsPlugin();
    // Periodic reminder polling is skipped in widget tests so fake-async
    // timers are not left pending when the test tree is disposed.
    if (!Get.isRegistered<AppointmentReminderService>() &&
        !_isWidgetTestBinding) {
      Get.put<AppointmentReminderService>(
        AppointmentReminderService(
          storageService: storage,
          apiClient: Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null,
          notificationScheduler: LocalAppointmentNotificationScheduler(
            plugin: localNotifications,
          ),
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<BookingRequestSoundService>()) {
      Get.put<BookingRequestSoundService>(
        BookingRequestSoundService(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<BookingRequestOverlayService>()) {
      Get.put<BookingRequestOverlayService>(
        BookingRequestOverlayService(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<BookingRequestPopupCoordinator>() &&
        !_isWidgetTestBinding) {
      Get.put<BookingRequestPopupCoordinator>(
        BookingRequestPopupCoordinator(
          overlayService: Get.find<BookingRequestOverlayService>(),
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<GooglePlacesService>() &&
        Get.isRegistered<ApiClient>() &&
        !_isWidgetTestBinding) {
      Get.put<GooglePlacesService>(
        GooglePlacesService(apiClient: Get.find<ApiClient>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<SocialAuthService>() &&
        !_isWidgetTestBinding &&
        Firebase.apps.isNotEmpty) {
      Get.put<SocialAuthService>(
        FirebaseSocialAuthService(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<PushNotificationService>() &&
        !_isWidgetTestBinding &&
        Firebase.apps.isNotEmpty) {
      final pushService = Get.put<PushNotificationService>(
        PushNotificationService(
          storageService: storage,
          apiClient: Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null,
          localNotificationsPlugin: localNotifications,
          popupCoordinator: Get.isRegistered<BookingRequestPopupCoordinator>()
              ? Get.find<BookingRequestPopupCoordinator>()
              : null,
        ),
        permanent: true,
      );
      pushService.initialize();
    }
  }
}
