import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/appointment_notification_scheduler.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/booking_request_overlay_service.dart';
import 'package:naiyo/core/services/booking_request_popup_coordinator.dart';
import 'package:naiyo/core/services/booking_request_sound_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/shared/notifications/presentation/controllers/notifications_controller.dart';

/// Top-level background handler required by firebase_messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }
}

/// Manages Firebase Cloud Messaging (FCM) token sync, foreground local banners,
/// and notification tap handling across consumer and merchant flows.
class PushNotificationService extends GetxService {
  PushNotificationService({
    required StorageService storageService,
    ApiClient? apiClient,
    FlutterLocalNotificationsPlugin? localNotificationsPlugin,
    this._soundService,
    this._popupCoordinator,
  }) : _storage = storageService,
       _api = apiClient,
       _localNotifications =
           localNotificationsPlugin ?? FlutterLocalNotificationsPlugin();

  static const String androidChannelId = 'naiyo_bookings';
  static const String androidChannelName = 'Booking Updates';
  static const String androidChannelDescription =
      'Notifications for booking requests, schedule proposals, and confirmations.';

  static const String bookingRequestChannelId = 'naiyo_booking_requests';
  static const String bookingRequestChannelName = 'New Booking Requests';
  static const String bookingRequestChannelDescription =
      'Alerts the merchant with a custom tone when a new booking request arrives.';

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        androidChannelId,
        androidChannelName,
        description: androidChannelDescription,
        importance: Importance.high,
      );

  static const AndroidNotificationChannel _bookingRequestChannel =
      AndroidNotificationChannel(
        bookingRequestChannelId,
        bookingRequestChannelName,
        description: bookingRequestChannelDescription,
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(
          BookingRequestSoundService.soundResourceName,
        ),
      );

  final StorageService _storage;
  final ApiClient? _api;
  final BookingRequestSoundService? _soundService;
  final BookingRequestPopupCoordinator? _popupCoordinator;
  final FlutterLocalNotificationsPlugin _localNotifications;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;
  bool _initialized = false;
  String? _lastSyncedToken;

  Future<void> initialize() async {
    if (_initialized || kIsWeb || Firebase.apps.isEmpty) return;
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    _initialized = true;

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: androidInit,
          iOS: iosInit,
        ),
        onDidReceiveNotificationResponse: (response) {
          _refreshActiveBookings();
          if (_tryOpenReminderFromJsonString(response.payload, force: true)) {
            return;
          }
          final payload = BookingRequestNotificationPayload.fromJsonString(
            response.payload,
          );
          if (payload != null) {
            unawaited(_openBookingRequestPopupFromTap(payload));
          }
        },
      );

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_androidChannel);
      await androidPlugin?.createNotificationChannel(_bookingRequestChannel);
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          LocalAppointmentNotificationScheduler.androidChannelId,
          LocalAppointmentNotificationScheduler.androidChannelName,
          description:
              LocalAppointmentNotificationScheduler.androidChannelDescription,
          importance: Importance.high,
          playSound: true,
        ),
      );

      _foregroundSub = FirebaseMessaging.onMessage.listen(
        _handleForegroundMessage,
      );
      _openedAppSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _handleMessageOpened,
      );
      _tokenRefreshSub = messaging.onTokenRefresh.listen(
        (token) => _registerTokenOnBackend(token),
      );

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpened(initialMessage);
      }

      // Handle cold start from a local notification tap in the tray.
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        final rawPayload = launchDetails?.notificationResponse?.payload;
        if (!_tryOpenReminderFromJsonString(rawPayload, force: true)) {
          final payload = BookingRequestNotificationPayload.fromJsonString(
            rawPayload,
          );
          if (payload != null) {
            unawaited(_openBookingRequestPopupFromTap(payload));
          }
        }
      }

      await syncTokenWithBackend();
    } catch (error) {
      debugPrint('PushNotificationService initialization error: $error');
    }
  }

  /// Registers the current device FCM token with the backend if authenticated.
  Future<void> syncTokenWithBackend() async {
    if (kIsWeb || Firebase.apps.isEmpty) return;
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    final authToken = _storage.readString(AppConstants.keyAuthToken)?.trim();
    if (authToken == null || authToken.isEmpty) return;

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        await _registerTokenOnBackend(token.trim());
      }
    } catch (error) {
      debugPrint('FCM getToken failed: $error');
    }
  }

  /// Removes the device FCM token from the backend (call on logout).
  Future<void> unregisterToken() async {
    final api = _api;
    final token = _lastSyncedToken;
    if (api == null || token == null || token.isEmpty) return;
    try {
      await api.post(
        ApiEndpoints.notificationsUnregisterToken,
        body: {'token': token},
      );
      _lastSyncedToken = null;
    } catch (error) {
      debugPrint('FCM unregister failed: $error');
    }
  }

  Future<void> _registerTokenOnBackend(String token) async {
    final api = _api;
    final authToken = _storage.readString(AppConstants.keyAuthToken)?.trim();
    if (api == null || authToken == null || authToken.isEmpty) return;

    final platform = Platform.isIOS ? 'ios' : 'android';
    final result = await api.post(
      ApiEndpoints.notificationsRegisterToken,
      body: {'token': token, 'platform': platform},
    );
    result.fold(
      onFailure: (failure) {
        debugPrint('FCM token sync failed: ${failure.message}');
      },
      onSuccess: (_) {
        _lastSyncedToken = token;
      },
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final isReminder = _isBookingReminderMessage(message);
    final isNewBookingRequest =
        !isReminder && _isMerchantNewBookingRequest(message);
    final bookingPayload = isNewBookingRequest
        ? BookingRequestNotificationPayload.fromRemoteMessage(message)
        : null;
    // The local notification (or the explicit tone for data-only messages)
    // already alerts the merchant, so suppress a duplicate in-app sound.
    _refreshActiveBookings(
      message: message,
      suppressMerchantSound: isNewBookingRequest || isReminder,
    );

    if (isReminder) {
      _showReminderPopupFromData(message.data, force: false);
    } else if (bookingPayload != null) {
      unawaited(_handleForegroundBookingRequestPopup(bookingPayload));
    }

    final notification = message.notification;
    if (notification == null) {
      if (isNewBookingRequest) {
        await _playBookingRequestSound();
      }
      return;
    }

    final title = notification.title ?? 'NAIYO';
    final body = notification.body ?? '';

    final localPayload = isReminder
        ? jsonEncode(message.data)
        : (bookingPayload?.toJsonString() ??
              message.data['targetRoute']?.toString());

    await _localNotifications.show(
      id: notification.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          isNewBookingRequest ? bookingRequestChannelId : androidChannelId,
          isNewBookingRequest ? bookingRequestChannelName : androidChannelName,
          channelDescription: isNewBookingRequest
              ? bookingRequestChannelDescription
              : androidChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          sound: isNewBookingRequest
              ? const RawResourceAndroidNotificationSound(
                  BookingRequestSoundService.soundResourceName,
                )
              : null,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: localPayload,
    );
  }

  bool _isBookingReminderMessage(RemoteMessage message) {
    return _isBookingReminderData(message.data);
  }

  bool _isBookingReminderData(Map<String, dynamic> data) {
    for (final key in const [
      'event',
      'eventType',
      'event_type',
      'type',
      'notificationType',
      'notification_type',
    ]) {
      final value = data[key]?.toString().trim().toLowerCase() ?? '';
      if (value == 'booking_reminder_15m' ||
          value.contains('booking_reminder')) {
        return true;
      }
    }
    return false;
  }

  void _showReminderPopupFromData(
    Map<String, dynamic> data, {
    required bool force,
  }) {
    if (!Get.isRegistered<AppointmentReminderService>()) return;
    Get.find<AppointmentReminderService>().showReminderFromPushData(
      data,
      force: force,
    );
  }

  bool _tryOpenReminderFromJsonString(String? raw, {required bool force}) {
    if (raw == null || raw.trim().isEmpty) return false;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        if (_isBookingReminderData(map)) {
          _showReminderPopupFromData(map, force: force);
          return true;
        }
      }
    } catch (_) {
      // Not a JSON reminder payload.
    }
    return false;
  }

  bool _isMerchantNewBookingRequest(RemoteMessage message) {
    final role = _storage
        .readString(AppConstants.keyUserRole)
        ?.trim()
        .toLowerCase();
    if (role != null && role.isNotEmpty && role != 'merchant') return false;

    final data = message.data;
    final rawValues = <String>[
      for (final key in const [
        'event',
        'eventType',
        'event_type',
        'type',
        'notificationType',
        'notification_type',
        'action',
        'status',
        'bookingStatus',
        'booking_status',
      ])
        if (data[key] != null) data[key].toString().trim().toLowerCase(),
    ].where((value) => value.isNotEmpty).toList();

    bool isNonNewRequestStatus(String value) {
      return value.contains('accept') ||
          value.contains('reject') ||
          value.contains('declin') ||
          value.contains('cancel') ||
          value.contains('propos') ||
          value.contains('reschedul') ||
          value.contains('confirm') ||
          value.contains('complet') ||
          value.contains('paid') ||
          value.contains('payment');
    }

    if (rawValues.any(isNonNewRequestStatus)) return false;
    if (rawValues.any(
      (value) =>
          value.contains('booking_request') ||
          value.contains('new_booking') ||
          value.contains('newbooking') ||
          value.contains('request_received') ||
          value.contains('booking_created') ||
          value == 'booking_requested' ||
          value == 'new_request' ||
          value == 'pending' ||
          value == 'request',
    )) {
      return true;
    }

    final title = (message.notification?.title ?? data['title'] ?? '')
        .toString()
        .toLowerCase();
    final body = (message.notification?.body ?? data['body'] ?? '')
        .toString()
        .toLowerCase();
    final text = '$title $body';
    final nonNewText = RegExp(
      r'\b(accepted|rejected|declined|cancelled|canceled|proposed|rescheduled|completed|confirmed|paid)\b',
    );
    if (nonNewText.hasMatch(text)) return false;
    return text.contains('new booking') ||
        ((text.contains('booking') || text.contains('appointment')) &&
            text.contains('request') &&
            (text.contains('new') || text.contains('received')));
  }

  Future<void> _playBookingRequestSound() async {
    final service =
        _soundService ??
        (Get.isRegistered<BookingRequestSoundService>()
            ? Get.find<BookingRequestSoundService>()
            : null);
    if (service == null) return;
    await service.play();
  }

  BookingRequestPopupCoordinator? get _resolvedPopupCoordinator =>
      _popupCoordinator ??
      (Get.isRegistered<BookingRequestPopupCoordinator>()
          ? Get.find<BookingRequestPopupCoordinator>()
          : null);

  Future<void> _handleForegroundBookingRequestPopup(
    BookingRequestNotificationPayload payload,
  ) async {
    await _resolvedPopupCoordinator?.handleForegroundBookingRequest(payload);
  }

  Future<void> _openBookingRequestPopupFromTap(
    BookingRequestNotificationPayload payload,
  ) async {
    await _resolvedPopupCoordinator?.openFromNotificationTap(payload);
  }

  void _handleMessageOpened(RemoteMessage message) {
    _refreshActiveBookings(message: message, suppressMerchantSound: true);
    if (_isBookingReminderMessage(message)) {
      _showReminderPopupFromData(message.data, force: true);
      return;
    }
    if (_isMerchantNewBookingRequest(message)) {
      final payload = BookingRequestNotificationPayload.fromRemoteMessage(
        message,
      );
      unawaited(_openBookingRequestPopupFromTap(payload));
    }
  }

  void _refreshActiveBookings({
    RemoteMessage? message,
    bool suppressMerchantSound = false,
  }) {
    if (Get.isRegistered<MerchantBookingsController>()) {
      Get.find<MerchantBookingsController>().loadBookings(
        playSoundForNewRequests: !suppressMerchantSound,
      );
    }
    if (Get.isRegistered<CustomerBookingsController>()) {
      final customerBookings = Get.find<CustomerBookingsController>();
      if (message != null) {
        customerBookings.applyPushUpdate(
          message.data,
          title: message.notification?.title,
          body: message.notification?.body,
        );
      }
      customerBookings.loadBookings();
    }
    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>().loadNotifications();
    }
  }

  @override
  void onClose() {
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
    _openedAppSub?.cancel();
    super.onClose();
  }
}
