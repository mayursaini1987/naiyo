import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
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
  }) : _storage = storageService,
       _api = apiClient;

  static const String androidChannelId = 'naiyo_bookings';
  static const String androidChannelName = 'Booking Updates';
  static const String androidChannelDescription =
      'Notifications for booking requests, schedule proposals, and confirmations.';

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        androidChannelId,
        androidChannelName,
        description: androidChannelDescription,
        importance: Importance.high,
      );

  final StorageService _storage;
  final ApiClient? _api;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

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
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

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
        },
      );

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_androidChannel);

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
      body: {
        'token': token,
        'platform': platform,
      },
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
    _refreshActiveBookings(message: message);

    final notification = message.notification;
    if (notification == null) return;

    final title = notification.title ?? 'NAIYO';
    final body = notification.body ?? '';

    await _localNotifications.show(
      id: notification.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          androidChannelId,
          androidChannelName,
          channelDescription: androidChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['targetRoute']?.toString(),
    );
  }

  void _handleMessageOpened(RemoteMessage message) {
    _refreshActiveBookings(message: message);
  }

  void _refreshActiveBookings({RemoteMessage? message}) {
    if (Get.isRegistered<MerchantBookingsController>()) {
      Get.find<MerchantBookingsController>().loadBookings();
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
