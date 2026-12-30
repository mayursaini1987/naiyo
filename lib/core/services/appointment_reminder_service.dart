import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/appointment_notification_scheduler.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/widgets/upcoming_appointment_popup.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/controllers/merchant_shell_controller.dart';

/// Watches upcoming appointments for both consumer and merchant accounts and
/// shows a detail popup 15 minutes before the next appointment starts.
///
/// Exact local notifications are scheduled **only** on the merchant's device;
/// no local notifications are scheduled on the consumer's device. When a
/// merchant reminder triggers, the merchant app notifies the server via
/// [ApiEndpoints.bookingsSendReminder] so the server pushes the reminder to
/// the consumer.
class AppointmentReminderService extends GetxService
    with WidgetsBindingObserver {
  AppointmentReminderService({
    StorageService? storageService,
    AppointmentNotificationScheduler? notificationScheduler,
    ApiClient? apiClient,
    DateTime Function()? nowProvider,
    this.onShowPopup,
    this.onTriggerConsumerReminder,
  }) : _storage = storageService,
       _scheduler = notificationScheduler,
       _api = apiClient,
       _now = nowProvider ?? DateTime.now;

  static const Duration reminderLeadTime = Duration(minutes: 15);
  static const Duration checkInterval = Duration(seconds: 30);
  static const String _storageKeyShownIds = 'naiyo_shown_appointment_reminders';
  static const String _storageKeyScheduled =
      'naiyo_scheduled_reminder_notifications';
  static const String _storageKeyTriggeredConsumer =
      'naiyo_triggered_consumer_reminders';
  static const int _maxStoredKeys = 100;

  final StorageService? _storage;
  final AppointmentNotificationScheduler? _scheduler;
  final ApiClient? _api;
  final DateTime Function() _now;
  final void Function(UpcomingAppointmentDetails details)? onShowPopup;
  final Future<void> Function(UpcomingAppointmentDetails details)?
  onTriggerConsumerReminder;

  final Set<String> _shownKeys = <String>{};
  final Set<String> _triggeredConsumerKeys = <String>{};
  final Map<int, String> _scheduledSignatures = <int, String>{};
  final Set<int> _merchantScheduledIds = <int>{};
  List<CustomerBookingItem> _customerBookings = const <CustomerBookingItem>[];
  List<MerchantBooking> _merchantBookings = const <MerchantBooking>[];

  Timer? _timer;
  bool _isMonitoring = false;
  bool _isPopupOpen = false;
  bool _loadedShownKeys = false;
  bool _loadedScheduled = false;
  bool _loadedTriggeredConsumer = false;
  bool _observerAttached = false;

  /// Starts periodic monitoring for the active session.
  void startMonitoring() {
    _loadShownKeys();
    _loadScheduled();
    _loadTriggeredConsumer();
    unawaited(_scheduler?.initialize());
    if (!_observerAttached) {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    }
    if (_isMonitoring) {
      checkAndShowReminder();
      return;
    }
    _isMonitoring = true;
    _timer?.cancel();
    _timer = Timer.periodic(checkInterval, (_) => checkAndShowReminder());
    _refreshFromRegisteredControllers();
    checkAndShowReminder();
  }

  /// Stops monitoring, cancels scheduled local notifications, and clears cached
  /// bookings (call on logout).
  void clearSession() {
    _timer?.cancel();
    _timer = null;
    _isMonitoring = false;
    _isPopupOpen = false;
    _customerBookings = const <CustomerBookingItem>[];
    _merchantBookings = const <MerchantBooking>[];
    _shownKeys.clear();
    _loadedShownKeys = false;
    _triggeredConsumerKeys.clear();
    _loadedTriggeredConsumer = false;
    _cancelAllScheduledNotifications();
  }

  /// Replaces cached consumer bookings and evaluates whether an in-app
  /// reminder popup is due. Consumer devices do **not** schedule local
  /// notifications; they receive reminders triggered by the merchant app
  /// via the server.
  void updateCustomerBookings(List<CustomerBookingItem> bookings) {
    _customerBookings = List<CustomerBookingItem>.unmodifiable(bookings);
    checkAndShowReminder();
  }

  /// Replaces cached merchant bookings, syncs exact local reminder
  /// notifications, and evaluates whether an in-app reminder popup is due.
  void updateMerchantBookings(List<MerchantBooking> bookings) {
    _merchantBookings = List<MerchantBooking>.unmodifiable(bookings);
    _syncMerchantScheduledNotifications(_merchantBookings);
    checkAndShowReminder();
  }

  /// Schedules or updates the exact 15-minute local reminder notification for
  /// a merchant booking. Cancels it if the booking is no longer pending/upcoming.
  Future<void> scheduleReminderForMerchantBooking(
    MerchantBooking booking,
  ) async {
    final scheduler = _scheduler;
    if (scheduler == null) return;
    _loadScheduled();

    final bookingId = _resolveBookingId(booking.id, booking.bookingCode);
    final id = appointmentReminderNotificationId(
      isMerchant: true,
      bookingId: bookingId,
    );
    final isEligible =
        booking.status == MerchantBookingStatus.upcoming ||
        booking.status == MerchantBookingStatus.pending;
    if (!isEligible) {
      await _cancelScheduledId(id, isMerchant: true);
      return;
    }

    final start = parseBookingStartTime(
      scheduledAt: booking.scheduledAt,
      dateLabel: booking.dateLabel,
      timeSlot: booking.timeSlot,
      dateTimeLabel: booking.timeLabel,
      referenceTime: _now(),
    );
    if (start == null) {
      await _cancelScheduledId(id, isMerchant: true);
      return;
    }

    final details = UpcomingAppointmentDetails.fromMerchantBooking(
      booking,
      start,
    );
    final client = booking.customerName.trim();
    final service = booking.serviceName.trim();
    final title = 'Next client in 15 minutes';
    final body = [
      if (client.isNotEmpty) client,
      if (service.isNotEmpty) service,
      'at ${details.displayTime}',
    ].join(' · ');

    await _scheduleIfChanged(
      id: id,
      isMerchant: true,
      appointmentStart: start,
      title: title,
      body: body,
      details: details,
    );
  }

  /// Cancels any scheduled exact 15-minute reminder notification for a
  /// merchant booking.
  Future<void> cancelReminderForBooking({
    required String bookingId,
    bool isMerchant = true,
  }) async {
    if (!isMerchant) return;
    final trimmed = bookingId.trim();
    if (trimmed.isEmpty) return;
    _loadScheduled();
    final id = appointmentReminderNotificationId(
      isMerchant: true,
      bookingId: trimmed,
    );
    await _cancelScheduledId(id);
  }

  /// Asks the server to send the 15-minute reminder notification to the
  /// consumer for [details]. Only runs for merchant reminders and deduplicates
  /// per `details.reminderKey`.
  Future<bool> triggerConsumerReminder(
    UpcomingAppointmentDetails details,
  ) async {
    if (!details.isMerchant) return false;
    final customTrigger = onTriggerConsumerReminder;
    final api = _api ??
        (Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null);
    if (customTrigger == null && api == null) return false;

    _loadTriggeredConsumer();
    final key = details.reminderKey;
    if (_triggeredConsumerKeys.contains(key)) return false;

    _markTriggeredConsumer(key);

    if (customTrigger != null) {
      try {
        await customTrigger(details);
        return true;
      } catch (error) {
        _triggeredConsumerKeys.remove(key);
        debugPrint('Failed to trigger consumer reminder ($key): $error');
        return false;
      }
    }

    try {
      final result = await api!.post(
        ApiEndpoints.bookingsSendReminder,
        body: <String, dynamic>{
          'bookingId': details.id,
          'bookingCode': details.bookingCode,
          'event': 'booking_reminder_15m',
          'scheduledAt': details.scheduledAt.toUtc().toIso8601String(),
          'minutesRemaining': details.minutesRemaining(_now()),
        },
      );
      var ok = false;
      result.fold(
        onFailure: (failure) {
          _triggeredConsumerKeys.remove(key);
          debugPrint(
            'Server consumer reminder failed (${details.id}): ${failure.message}',
          );
        },
        onSuccess: (_) {
          ok = true;
        },
      );
      return ok;
    } catch (error) {
      _triggeredConsumerKeys.remove(key);
      debugPrint('Server consumer reminder error (${details.id}): $error');
      return false;
    }
  }

  void _syncMerchantScheduledNotifications(List<MerchantBooking> bookings) {
    if (_scheduler == null) return;
    _loadScheduled();

    final seenIds = <int>{};
    for (final booking in bookings) {
      final bookingId = _resolveBookingId(booking.id, booking.bookingCode);
      final id = appointmentReminderNotificationId(
        isMerchant: true,
        bookingId: bookingId,
      );
      seenIds.add(id);
      unawaited(scheduleReminderForMerchantBooking(booking));
    }

    final staleIds = _merchantScheduledIds
        .where((id) => !seenIds.contains(id))
        .toList();
    for (final id in staleIds) {
      unawaited(_cancelScheduledId(id));
    }
  }

  Future<void> _scheduleIfChanged({
    required int id,
    required bool isMerchant,
    required DateTime appointmentStart,
    required String title,
    required String body,
    required UpcomingAppointmentDetails details,
  }) async {
    final scheduler = _scheduler;
    if (scheduler == null || !isMerchant) return;

    final reminderAt = appointmentStart.subtract(reminderLeadTime);
    if (!reminderAt.isAfter(_now())) {
      await _cancelScheduledId(id);
      return;
    }

    final signature = '${details.reminderKey}|$title|$body';
    if (_scheduledSignatures[id] == signature) return;

    // Cancel any existing alarm for the same booking before scheduling the
    // updated time/details.
    if (_scheduledSignatures.containsKey(id)) {
      await scheduler.cancelReminder(id);
    }

    await scheduler.scheduleReminder(
      id: id,
      scheduledAt: reminderAt,
      title: title,
      body: body,
      payload: jsonEncode(details.toPushData()),
    );

    _scheduledSignatures[id] = signature;
    _merchantScheduledIds.add(id);
    _persistScheduled();
  }

  Future<void> _cancelScheduledId(int id, {bool isMerchant = true}) async {
    if (!isMerchant) return;
    final scheduler = _scheduler;
    final wasTracked = _scheduledSignatures.remove(id) != null;
    _merchantScheduledIds.remove(id);
    if (wasTracked) {
      _persistScheduled();
      if (scheduler != null) {
        await scheduler.cancelReminder(id);
      }
    }
  }

  void _cancelAllScheduledNotifications() {
    _loadScheduled();
    final ids = _scheduledSignatures.keys.toList();
    _scheduledSignatures.clear();
    _merchantScheduledIds.clear();
    _loadedScheduled = false;
    _persistScheduled();
    if (ids.isNotEmpty && _scheduler != null) {
      unawaited(_scheduler.cancelAllReminders(ids));
    }
  }

  static String _resolveBookingId(String id, String fallbackCode) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return fallbackCode.trim();
  }

  void _loadScheduled() {
    if (_loadedScheduled) return;
    _loadedScheduled = true;
    final raw = _storage?.readString(_storageKeyScheduled);
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        decoded.forEach((key, value) {
          final id = int.tryParse(key.toString());
          if (id == null || value == null) return;
          final sig = value.toString();
          _scheduledSignatures[id] = sig;
          _merchantScheduledIds.add(id);
        });
      }
    } catch (_) {
      // Ignore corrupted local cache.
    }
  }

  void _persistScheduled() {
    final storage = _storage;
    if (storage == null) return;
    final encoded = <String, String>{
      for (final entry in _scheduledSignatures.entries)
        entry.key.toString(): entry.value,
    };
    unawaited(storage.writeString(_storageKeyScheduled, jsonEncode(encoded)));
  }

  void _loadTriggeredConsumer() {
    if (_loadedTriggeredConsumer) return;
    _loadedTriggeredConsumer = true;
    final raw = _storage?.readString(_storageKeyTriggeredConsumer);
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _triggeredConsumerKeys.addAll(decoded.map((e) => e.toString()));
      }
    } catch (_) {
      // Ignore corrupted local cache.
    }
  }

  void _markTriggeredConsumer(String key) {
    _triggeredConsumerKeys.add(key);
    final storage = _storage;
    if (storage == null) return;
    final list = _triggeredConsumerKeys.toList();
    final trimmed = list.length > _maxStoredKeys
        ? list.sublist(list.length - _maxStoredKeys)
        : list;
    unawaited(
      storage.writeString(_storageKeyTriggeredConsumer, jsonEncode(trimmed)),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshFromRegisteredControllers();
      checkAndShowReminder();
    }
  }

  void _refreshFromRegisteredControllers() {
    if (Get.isRegistered<CustomerBookingsController>()) {
      final controller = Get.find<CustomerBookingsController>();
      if (controller.bookings.isNotEmpty) {
        _customerBookings = List<CustomerBookingItem>.unmodifiable(
          controller.bookings,
        );
      } else if (!controller.isLoading.value) {
        unawaited(controller.loadBookings());
      }
    }
    if (Get.isRegistered<MerchantBookingsController>()) {
      final controller = Get.find<MerchantBookingsController>();
      if (controller.bookings.isNotEmpty) {
        _merchantBookings = List<MerchantBooking>.unmodifiable(
          controller.bookings,
        );
      } else if (!controller.isLoading.value) {
        unawaited(controller.loadBookings());
      }
    }
  }

  /// Returns the earliest upcoming appointment whose start time is within
  /// `(now, now + 15 minutes]` and has not yet been shown.
  UpcomingAppointmentDetails? findNextDueAppointment({
    DateTime? referenceTime,
    bool? isMerchantOverride,
  }) {
    _loadShownKeys();
    final now = referenceTime ?? _now();
    final isMerchant =
        isMerchantOverride ??
        (_storage?.readString(AppConstants.keyUserRole) == 'merchant');

    final candidates = <UpcomingAppointmentDetails>[];

    if (isMerchant) {
      for (final booking in _merchantBookings) {
        if (booking.status != MerchantBookingStatus.upcoming) continue;
        final start = parseBookingStartTime(
          scheduledAt: booking.scheduledAt,
          dateLabel: booking.dateLabel,
          timeSlot: booking.timeSlot,
          dateTimeLabel: booking.timeLabel,
          referenceTime: now,
        );
        if (start == null) continue;
        if (!_isWithinReminderWindow(start, now)) continue;
        final details = UpcomingAppointmentDetails.fromMerchantBooking(
          booking,
          start,
        );
        if (_shownKeys.contains(details.reminderKey)) continue;
        candidates.add(details);
      }
    } else {
      for (final booking in _customerBookings) {
        if (booking.status != CustomerBookingStatus.upcoming) continue;
        final start = parseBookingStartTime(
          scheduledAt: booking.scheduledAt,
          dateLabel: booking.dateLabel,
          timeSlot: booking.timeSlot,
          dateTimeLabel: booking.dateTimeLabel,
          referenceTime: now,
        );
        if (start == null) continue;
        if (!_isWithinReminderWindow(start, now)) continue;
        final details = UpcomingAppointmentDetails.fromCustomerBooking(
          booking,
          start,
        );
        if (_shownKeys.contains(details.reminderKey)) continue;
        candidates.add(details);
      }
    }

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return candidates.first;
  }

  /// Evaluates the next due appointment and displays the popup if one is ready.
  bool checkAndShowReminder() {
    if (_isPopupOpen) return false;

    final next = findNextDueAppointment();
    if (next == null) return false;

    return showReminderFromDetails(next);
  }

  /// Displays the reminder popup from a server-pushed FCM data payload.
  /// Set [force] to `true` when the user explicitly tapped a notification.
  bool showReminderFromPushData(
    Map<String, dynamic> data, {
    bool force = false,
  }) {
    final isMerchant =
        _storage?.readString(AppConstants.keyUserRole) == 'merchant';
    final details = UpcomingAppointmentDetails.fromPushData(
      data,
      isMerchantFallback: isMerchant,
      referenceTime: _now(),
    );
    if (details == null) return false;
    return showReminderFromDetails(details, force: force);
  }

  /// Displays the reminder popup for [details], deduplicating against already
  /// shown reminders unless [force] is `true`. When a merchant reminder fires,
  /// asks the server to send the reminder notification to the consumer.
  bool showReminderFromDetails(
    UpcomingAppointmentDetails details, {
    bool force = false,
  }) {
    _loadShownKeys();
    if (details.isMerchant) {
      unawaited(triggerConsumerReminder(details));
    }
    if (_isPopupOpen) return false;
    if (!force && _shownKeys.contains(details.reminderKey)) return false;

    final customHandler = onShowPopup;
    if (customHandler != null) {
      _markShown(details.reminderKey);
      customHandler(details);
      return true;
    }

    if (Get.context == null) return false;

    _isPopupOpen = true;
    _markShown(details.reminderKey);
    Get.dialog<void>(
      UpcomingAppointmentPopup(
        appointment: details,
        now: _now(),
        onDismiss: () {
          if (Get.isDialogOpen ?? false) Get.back<void>();
        },
        onViewBookings: () {
          if (Get.isDialogOpen ?? false) Get.back<void>();
          if (details.isMerchant) {
            if (Get.isRegistered<MerchantShellController>()) {
              Get.find<MerchantShellController>().changeTab(1);
            }
          } else {
            if (Get.isRegistered<CustomerShellController>()) {
              Get.find<CustomerShellController>().changeTab(2);
            }
          }
        },
      ),
      barrierDismissible: true,
    ).whenComplete(() {
      _isPopupOpen = false;
    });
    return true;
  }

  static bool _isWithinReminderWindow(DateTime start, DateTime now) {
    final remaining = start.difference(now);
    return !remaining.isNegative &&
        remaining > Duration.zero &&
        remaining <= reminderLeadTime;
  }

  void _loadShownKeys() {
    if (_loadedShownKeys) return;
    _loadedShownKeys = true;
    final raw = _storage?.readString(_storageKeyShownIds);
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _shownKeys.addAll(decoded.map((e) => e.toString()));
      }
    } catch (_) {
      // Ignore corrupted local cache.
    }
  }

  void _markShown(String key) {
    _shownKeys.add(key);
    final storage = _storage;
    if (storage == null) return;
    final list = _shownKeys.toList();
    final trimmed = list.length > _maxStoredKeys
        ? list.sublist(list.length - _maxStoredKeys)
        : list;
    unawaited(storage.writeString(_storageKeyShownIds, jsonEncode(trimmed)));
  }

  /// Resolves an appointment start [DateTime] in local time from [scheduledAt]
  /// or by parsing [dateLabel]/[timeSlot]/[dateTimeLabel].
  static DateTime? parseBookingStartTime({
    DateTime? scheduledAt,
    String? dateLabel,
    String? timeSlot,
    String? dateTimeLabel,
    DateTime? referenceTime,
  }) {
    if (scheduledAt != null) {
      return scheduledAt.toLocal();
    }

    final now = referenceTime ?? DateTime.now();
    var rawDate = (dateLabel ?? '').trim();
    var rawTime = (timeSlot ?? '').trim();
    final combined = (dateTimeLabel ?? '').trim();

    if ((rawDate.isEmpty || rawTime.isEmpty) && combined.isNotEmpty) {
      final parts = combined.split(RegExp(r'\s*(?:-|·|•)\s*'));
      if (parts.length >= 2) {
        if (rawDate.isEmpty) rawDate = parts.first.trim();
        if (rawTime.isEmpty) rawTime = parts[1].trim();
      }
    }

    if (rawDate.isEmpty || rawTime.isEmpty) return null;

    final parsedDate = _parseDateLabel(rawDate, now);
    final parsedMinutes = _parseTimeToMinutes(rawTime);
    if (parsedDate == null || parsedMinutes == null) return null;

    return DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      parsedMinutes ~/ 60,
      parsedMinutes % 60,
    );
  }

  static DateTime? _parseDateLabel(String raw, DateTime now) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'today') {
      return DateTime(now.year, now.month, now.day);
    }
    if (lower == 'tomorrow') {
      final t = DateTime(now.year, now.month, now.day);
      return t.add(const Duration(days: 1));
    }

    final isoMatch = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
    if (isoMatch != null) {
      final year = int.tryParse(isoMatch.group(1)!);
      final month = int.tryParse(isoMatch.group(2)!);
      final day = int.tryParse(isoMatch.group(3)!);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }

    // Strip leading weekday names like "Mon, " or "Monday, "
    final cleaned = raw
        .trim()
        .replaceFirst(RegExp(r'^[A-Za-z]+,\s*'), '')
        .replaceAll(',', '')
        .trim();

    const monthMap = <String, int>{
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'sept': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };

    // Match "28 Dec 2026" or "28 Dec"
    final dmyMatch = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]+)(?:\s+(\d{4}))?$',
    ).firstMatch(cleaned);
    if (dmyMatch != null) {
      final day = int.tryParse(dmyMatch.group(1)!);
      final month = monthMap[dmyMatch.group(2)!.toLowerCase()];
      final explicitYear = dmyMatch.group(3) != null
          ? int.tryParse(dmyMatch.group(3)!)
          : null;
      if (day != null && month != null) {
        return _resolveYear(month, day, explicitYear, now);
      }
    }

    // Match "Dec 28 2026" or "Dec 28"
    final mdyMatch = RegExp(
      r'^([A-Za-z]+)\s+(\d{1,2})(?:\s+(\d{4}))?$',
    ).firstMatch(cleaned);
    if (mdyMatch != null) {
      final month = monthMap[mdyMatch.group(1)!.toLowerCase()];
      final day = int.tryParse(mdyMatch.group(2)!);
      final explicitYear = mdyMatch.group(3) != null
          ? int.tryParse(mdyMatch.group(3)!)
          : null;
      if (day != null && month != null) {
        return _resolveYear(month, day, explicitYear, now);
      }
    }

    return null;
  }

  static DateTime _resolveYear(
    int month,
    int day,
    int? explicitYear,
    DateTime now,
  ) {
    if (explicitYear != null) {
      return DateTime(explicitYear, month, day);
    }
    var candidate = DateTime(now.year, month, day);
    final threshold = DateTime(now.year, now.month, now.day).subtract(
      const Duration(days: 30),
    );
    if (candidate.isBefore(threshold)) {
      candidate = DateTime(now.year + 1, month, day);
    }
    return candidate;
  }

  static int? _parseTimeToMinutes(String raw) {
    final trimmed = raw.trim().toUpperCase();
    final ampmMatch = RegExp(
      r'^(\d{1,2})(?::(\d{2}))?\s*(AM|PM)$',
    ).firstMatch(trimmed);
    if (ampmMatch != null) {
      var hour = int.parse(ampmMatch.group(1)!);
      final minute = ampmMatch.group(2) != null
          ? int.parse(ampmMatch.group(2)!)
          : 0;
      final period = ampmMatch.group(3)!;
      if (hour < 1 || hour > 12 || minute < 0 || minute > 59) return null;
      if (period == 'AM') {
        hour = hour == 12 ? 0 : hour;
      } else {
        hour = hour == 12 ? 12 : hour + 12;
      }
      return hour * 60 + minute;
    }

    final h24Match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(
      trimmed,
    );
    if (h24Match != null) {
      final hour = int.parse(h24Match.group(1)!);
      final minute = int.parse(h24Match.group(2)!);
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return hour * 60 + minute;
    }
    return null;
  }

  @override
  void onClose() {
    _timer?.cancel();
    _timer = null;
    if (_observerAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _observerAttached = false;
    }
    super.onClose();
  }
}
