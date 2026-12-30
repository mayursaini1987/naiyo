import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Deterministic 31-bit positive notification ID for a booking reminder.
int appointmentReminderNotificationId({
  required bool isMerchant,
  required String bookingId,
}) {
  final role = isMerchant ? 'merchant' : 'consumer';
  final input = 'naiyo_reminder:$role:${bookingId.trim()}';
  var hash = 0x811c9dc5;
  for (final codeUnit in input.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  final masked = hash & 0x7fffffff;
  return masked == 0 ? 1 : masked;
}

/// Platform abstraction for scheduling, updating, and cancelling exact local
/// 15-minute appointment reminder notifications.
abstract class AppointmentNotificationScheduler {
  Future<void> initialize();

  Future<void> scheduleReminder({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
    required String payload,
  });

  Future<void> cancelReminder(int id);

  Future<void> cancelAllReminders(Iterable<int> ids);
}

/// [AppointmentNotificationScheduler] backed by `flutter_local_notifications`.
class LocalAppointmentNotificationScheduler
    implements AppointmentNotificationScheduler {
  LocalAppointmentNotificationScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    this.onNotificationResponse,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String androidChannelId = 'naiyo_appointment_reminders';
  static const String androidChannelName = 'Appointment Reminders';
  static const String androidChannelDescription =
      'Exact 15-minute reminders before your upcoming appointments.';

  static const AndroidNotificationChannel _reminderChannel =
      AndroidNotificationChannel(
        androidChannelId,
        androidChannelName,
        description: androidChannelDescription,
        importance: Importance.high,
        playSound: true,
      );

  final FlutterLocalNotificationsPlugin _plugin;
  final void Function(NotificationResponse response)? onNotificationResponse;

  bool _initialized = false;
  bool _timeZonesInitialized = false;
  Future<void>? _initFuture;

  bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Future<void> initialize() {
    if (_initialized || !_isSupportedPlatform) return Future<void>.value();
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    try {
      _ensureTimeZones();

      if (onNotificationResponse != null) {
        const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
        const iosInit = DarwinInitializationSettings();
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: androidInit,
            iOS: iosInit,
          ),
          onDidReceiveNotificationResponse: onNotificationResponse,
        );
      }

      if (Platform.isAndroid) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await androidPlugin?.createNotificationChannel(_reminderChannel);
        await androidPlugin?.requestNotificationsPermission();
        final canExact = await androidPlugin?.canScheduleExactNotifications();
        if (canExact == false) {
          await androidPlugin?.requestExactAlarmsPermission();
        }
      } else if (Platform.isIOS) {
        final iosPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      _initialized = true;
    } catch (error) {
      debugPrint(
        'LocalAppointmentNotificationScheduler initialization error: $error',
      );
      _initFuture = null;
    }
  }

  void _ensureTimeZones() {
    if (_timeZonesInitialized) return;
    tz_data.initializeTimeZones();
    _timeZonesInitialized = true;
  }

  @override
  Future<void> scheduleReminder({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
    required String payload,
  }) async {
    if (!_isSupportedPlatform) return;
    await initialize();
    _ensureTimeZones();

    try {
      final scheduleMode = await _resolveAndroidScheduleMode();
      final scheduledTz = tz.TZDateTime.from(scheduledAt.toUtc(), tz.UTC);

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledTz,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            androidChannelId,
            androidChannelName,
            channelDescription: androidChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: scheduleMode,
        payload: payload,
      );
    } catch (error) {
      debugPrint('Failed to schedule appointment reminder ($id): $error');
    }
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    if (!Platform.isAndroid) return AndroidScheduleMode.exactAllowWhileIdle;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canExact = await androidPlugin?.canScheduleExactNotifications();
    if (canExact == false) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  @override
  Future<void> cancelReminder(int id) async {
    if (!_isSupportedPlatform) return;
    try {
      await _plugin.cancel(id: id);
    } catch (error) {
      debugPrint('Failed to cancel appointment reminder ($id): $error');
    }
  }

  @override
  Future<void> cancelAllReminders(Iterable<int> ids) async {
    if (!_isSupportedPlatform) return;
    for (final id in ids) {
      await cancelReminder(id);
    }
  }
}
