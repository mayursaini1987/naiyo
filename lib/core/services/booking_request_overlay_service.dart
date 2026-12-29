import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';

/// Action triggered from a booking request notification tray tap or overlay card.
enum BookingRequestOverlayAction {
  view,
  accept,
  reject,
  propose;

  static BookingRequestOverlayAction fromString(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'accept':
        return BookingRequestOverlayAction.accept;
      case 'reject':
        return BookingRequestOverlayAction.reject;
      case 'propose':
        return BookingRequestOverlayAction.propose;
      default:
        return BookingRequestOverlayAction.view;
    }
  }
}

/// Event delivered from the native Android layer when a user taps a booking
/// request notification in the tray or interacts with the overlay card.
class BookingRequestOverlayEvent {
  const BookingRequestOverlayEvent({
    required this.payload,
    required this.action,
  });

  final BookingRequestNotificationPayload payload;
  final BookingRequestOverlayAction action;
}

/// Normalized booking request payload extracted from an FCM push notification,
/// local notification payload, or native overlay intent.
class BookingRequestNotificationPayload {
  const BookingRequestNotificationPayload({
    required this.bookingId,
    required this.bookingCode,
    required this.customerName,
    required this.serviceName,
    this.serviceCategory = '',
    this.barberName = '',
    this.dateLabel = '',
    this.timeSlot = '',
    this.timeLabel = '',
    this.price = 0,
    this.title = '',
    this.body = '',
    this.rawDataJson = '{}',
  });

  final String bookingId;
  final String bookingCode;
  final String customerName;
  final String serviceName;
  final String serviceCategory;
  final String barberName;
  final String dateLabel;
  final String timeSlot;
  final String timeLabel;
  final double price;
  final String title;
  final String body;
  final String rawDataJson;

  bool get needsStylistAssignment => isAnyStylistSelection(barberName);

  String get displayStylist => formatStylistDisplayName(barberName);

  String get displayTimeLabel {
    if (timeLabel.trim().isNotEmpty) return timeLabel.trim();
    final parts = [
      dateLabel.trim(),
      timeSlot.trim(),
    ].where((p) => p.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.join(' · ') : 'See details';
  }

  String get formattedPrice {
    if (price <= 0) return '—';
    return price % 1 == 0
        ? '₹${price.toInt()}'
        : '₹${price.toStringAsFixed(2)}';
  }

  /// Stable deduplication key for avoiding duplicate popups.
  String get dedupKey {
    final id = bookingId.trim();
    if (id.isNotEmpty) return id;
    final code = bookingCode.trim();
    if (code.isNotEmpty && code != 'NEW') return code;
    return '$customerName|$serviceName|$displayTimeLabel';
  }

  MerchantBooking toMerchantBooking() {
    return MerchantBooking(
      id: bookingId.trim().isNotEmpty ? bookingId.trim() : bookingCode.trim(),
      bookingCode: bookingCode.trim().isNotEmpty ? bookingCode.trim() : 'NEW',
      customerName: customerName.trim().isNotEmpty
          ? customerName.trim()
          : 'New Client',
      serviceName: serviceName.trim().isNotEmpty
          ? serviceName.trim()
          : 'Booking request',
      serviceCategory: serviceCategory.trim().isNotEmpty
          ? serviceCategory.trim()
          : null,
      barberName: barberName.trim().isNotEmpty
          ? barberName.trim()
          : 'Any Stylist',
      timeLabel: displayTimeLabel,
      dateLabel: dateLabel.trim().isNotEmpty ? dateLabel.trim() : null,
      timeSlot: timeSlot.trim().isNotEmpty ? timeSlot.trim() : null,
      price: price,
      status: MerchantBookingStatus.pending,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'bookingId': bookingId,
    'bookingCode': bookingCode,
    'customerName': customerName,
    'serviceName': serviceName,
    'serviceCategory': serviceCategory,
    'barberName': barberName,
    'dateLabel': dateLabel,
    'timeSlot': timeSlot,
    'timeLabel': timeLabel,
    'price': price,
    'title': title,
    'body': body,
    'rawDataJson': rawDataJson,
  };

  String toJsonString() => jsonEncode(toJson());

  static BookingRequestNotificationPayload? fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final map = <String, dynamic>{};
      decoded.forEach((key, value) {
        if (key != null && value != null) {
          map[key.toString()] = value;
        }
      });
      return BookingRequestNotificationPayload.fromDataMap(
        map,
        title: map['title']?.toString() ?? '',
        body: map['body']?.toString() ?? '',
        rawDataJson: map['rawDataJson']?.toString() ?? raw,
      );
    } catch (_) {
      return null;
    }
  }

  factory BookingRequestNotificationPayload.fromRemoteMessage(
    RemoteMessage message,
  ) {
    final data = <String, dynamic>{};
    message.data.forEach((key, value) {
      if (value != null) data[key] = value;
    });
    return BookingRequestNotificationPayload.fromDataMap(
      data,
      title: message.notification?.title ?? data['title']?.toString() ?? '',
      body: message.notification?.body ?? data['body']?.toString() ?? '',
      rawDataJson: jsonEncode(data),
    );
  }

  factory BookingRequestNotificationPayload.fromDataMap(
    Map<String, dynamic> data, {
    String title = '',
    String body = '',
    String rawDataJson = '{}',
  }) {
    String firstNonBlank(List<String> keys) {
      for (final key in keys) {
        final value = data[key]?.toString().trim();
        if (value != null && value.isNotEmpty) return value;
      }
      return '';
    }

    final bookingId = firstNonBlank(const [
      'bookingId',
      'booking_id',
      'id',
      'requestId',
      'request_id',
    ]);
    final rawCode = firstNonBlank(const [
      'bookingCode',
      'booking_code',
      'code',
      'serviceId',
      'service_id',
    ]);
    final bookingCode = rawCode.isNotEmpty
        ? rawCode
        : (bookingId.isNotEmpty ? '#$bookingId' : 'NEW');
    final rawCustomerName = firstNonBlank(const [
      'customerName',
      'customer_name',
      'customerFullName',
      'customer_full_name',
      'clientName',
      'client_name',
      'userName',
      'user_name',
      'userFullName',
      'user_full_name',
      'bookedBy',
      'booked_by',
      'guestName',
      'guest_name',
      'customer',
      'name',
    ]);
    final customerName = rawCustomerName.toLowerCase() == 'new client'
        ? ''
        : rawCustomerName;
    final rawServiceName = firstNonBlank(const [
      'serviceName',
      'service_name',
      'services',
      'service',
    ]);
    final trimmedBody = body.trim();
    final serviceName =
        (rawServiceName.toLowerCase() == 'booking request' ||
            (trimmedBody.isNotEmpty && rawServiceName == trimmedBody))
        ? ''
        : rawServiceName;
    final serviceCategory = firstNonBlank(const [
      'serviceCategory',
      'service_category',
      'category',
    ]);
    final barberName = firstNonBlank(const [
      'barberName',
      'barber_name',
      'stylistName',
      'stylist_name',
      'stylist',
    ]);
    final dateLabel = firstNonBlank(const [
      'dateLabel',
      'date_label',
      'bookingDate',
      'booking_date',
      'scheduledDate',
      'scheduled_date',
      'appointmentDate',
      'appointment_date',
      'date',
    ]);
    final timeSlot = firstNonBlank(const [
      'timeSlot',
      'time_slot',
      'bookingTime',
      'booking_time',
      'scheduledTime',
      'scheduled_time',
      'appointmentTime',
      'appointment_time',
      'startTime',
      'start_time',
      'slot',
      'time',
    ]);
    final rawTimeLabel = firstNonBlank(const [
      'timeLabel',
      'time_label',
      'dateTimeLabel',
      'date_time_label',
      'scheduledLabel',
      'scheduled_label',
      'scheduledAt',
      'scheduled_at',
      'dateTime',
      'date_time',
      'appointmentDateTime',
      'appointment_date_time',
    ]);
    final timeLabel = rawTimeLabel.toLowerCase() == 'see details'
        ? ''
        : rawTimeLabel;
    final priceRaw = firstNonBlank(const [
      'price',
      'totalAmount',
      'total_amount',
      'amount',
    ]).replaceAll('₹', '').replaceAll(',', '').trim();
    final price = double.tryParse(priceRaw) ?? 0;

    final parsedBody = _parseRequestBody(body);
    final resolvedCustomerName = customerName.isNotEmpty
        ? customerName
        : parsedBody.customerName;
    final resolvedServiceName = serviceName.isNotEmpty
        ? serviceName
        : parsedBody.serviceName;
    final resolvedTimeLabel = timeLabel.isNotEmpty
        ? timeLabel
        : ((dateLabel.isEmpty && timeSlot.isEmpty) ? parsedBody.timeLabel : '');
    final resolvedPrice = price > 0 ? price : parsedBody.price;

    return BookingRequestNotificationPayload(
      bookingId: bookingId,
      bookingCode: bookingCode,
      customerName: resolvedCustomerName.isNotEmpty
          ? resolvedCustomerName
          : 'New Client',
      serviceName: resolvedServiceName.isNotEmpty
          ? resolvedServiceName
          : (body.trim().isNotEmpty ? body.trim() : 'Booking request'),
      serviceCategory: serviceCategory,
      barberName: barberName,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      timeLabel: resolvedTimeLabel,
      price: resolvedPrice,
      title: title.trim(),
      body: body.trim(),
      rawDataJson: rawDataJson,
    );
  }

  /// Extracts customer name, service name, appointment date/time, and amount
  /// from a notification body like:
  /// "Mayur Saini requested Classic Haircut on Tue, Dec 29 7:30 PM · Total: ₹100"
  static ({
    String customerName,
    String serviceName,
    String timeLabel,
    double price,
  })
  _parseRequestBody(String rawBody) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) {
      return (customerName: '', serviceName: '', timeLabel: '', price: 0);
    }

    String extractPriceAndClean(String segment, void Function(double) onPrice) {
      final priceMatch = RegExp(
        r'(?:total\s*(?:amount)?\s*[:\-]?\s*)?(?:₹|rs\.?|inr)\s*([\d,]+(?:\.\d+)?)',
        caseSensitive: false,
      ).firstMatch(segment);
      if (priceMatch != null) {
        onPrice(double.tryParse(priceMatch.group(1)!.replaceAll(',', '')) ?? 0);
      }
      // Strip "· Total: ₹100 (...)" / "• ₹100" / "| Rs. 100" so Date & Time only
      // contains the appointment date and time.
      return segment
          .replaceFirst(
            RegExp(
              r'\s*(?:[·•|,\-–—]\s*)?(?:total\b|amount\b|₹|rs\.?\s*\d|inr\s*\d).*$',
              caseSensitive: false,
              dotAll: true,
            ),
            '',
          )
          .trim();
    }

    final primaryMatch = RegExp(
      r'^(.+?)\s+(?:has\s+)?(?:requested|booked)\s+(.+?)\s+(?:on|for)\s+(.+?)(?:\.\s+.*|\.)?$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);
    if (primaryMatch != null) {
      var parsedPrice = 0.0;
      final cleanedTimeLabel = extractPriceAndClean(
        primaryMatch.group(3)?.trim() ?? '',
        (p) => parsedPrice = p,
      );
      return (
        customerName: primaryMatch.group(1)?.trim() ?? '',
        serviceName: primaryMatch.group(2)?.trim() ?? '',
        timeLabel: cleanedTimeLabel,
        price: parsedPrice,
      );
    }

    final fromMatch = RegExp(
      r'^(?:new\s+booking(?:\s+request)?\s+)?from\s+(.+?)(?:\s+for\s+(.+?))?(?:\s+on\s+(.+?))?(?:\.\s+.*|\.)?$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);
    if (fromMatch != null) {
      var parsedPrice = 0.0;
      final rawService = fromMatch.group(2)?.trim() ?? '';
      final rawSchedule = fromMatch.group(3)?.trim() ?? '';
      final cleanedTimeLabel = rawSchedule.isNotEmpty
          ? extractPriceAndClean(rawSchedule, (p) => parsedPrice = p)
          : '';
      final cleanedService = rawService.isNotEmpty
          ? extractPriceAndClean(
              rawService,
              (p) {
                if (parsedPrice <= 0) parsedPrice = p;
              },
            )
          : '';
      return (
        customerName: fromMatch.group(1)?.trim() ?? '',
        serviceName: cleanedService,
        timeLabel: cleanedTimeLabel,
        price: parsedPrice,
      );
    }

    return (customerName: '', serviceName: '', timeLabel: '', price: 0);
  }
}

/// Bridge to Android's SYSTEM_ALERT_WINDOW ("Display Over Other Apps") overlay
/// permission, floating booking request card service, and launch/intent events.
class BookingRequestOverlayService extends GetxService {
  static const String methodChannelName =
      'com.naiyo.app/booking_request_overlay';
  static const MethodChannel _channel = MethodChannel(methodChannelName);

  final StreamController<BookingRequestOverlayEvent> _eventController =
      StreamController<BookingRequestOverlayEvent>.broadcast();

  bool _handlerRegistered = false;

  Stream<BookingRequestOverlayEvent> get events => _eventController.stream;

  void attachChannelHandler() {
    if (_handlerRegistered || kIsWeb || !Platform.isAndroid) return;
    _handlerRegistered = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onOverlayPayload') {
        final event = _parseEvent(call.arguments);
        if (event != null) {
          _eventController.add(event);
        }
      }
    });
  }

  /// Returns whether Android "Display Over Other Apps" permission is granted.
  /// Returns `false` on unsupported platforms or when no native handler exists.
  Future<bool> canDrawOverlays() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;
    } on MissingPluginException {
      return false;
    } catch (error) {
      debugPrint('BookingRequestOverlayService canDrawOverlays failed: $error');
      return false;
    }
  }

  /// Opens the Android system settings screen to grant "Display Over Other Apps"
  /// if not already granted. Returns the current granted state before opening.
  Future<bool> requestOverlayPermission() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('requestOverlayPermission') ??
          false;
    } on MissingPluginException {
      return false;
    } catch (error) {
      debugPrint(
        'BookingRequestOverlayService requestOverlayPermission failed: $error',
      );
      return false;
    }
  }

  /// Requests Android to display the native floating booking request card over
  /// other apps. Returns `true` if displayed, `false` otherwise (e.g., denied).
  Future<bool> showOverlay(BookingRequestNotificationPayload payload) async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('showOverlay', {
            'payload': payload.toJsonString(),
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } catch (error) {
      debugPrint('BookingRequestOverlayService showOverlay failed: $error');
      return false;
    }
  }

  /// Dismisses any currently displayed native floating overlay card.
  Future<void> dismissOverlay() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('dismissOverlay');
    } on MissingPluginException {
      // No native handler (e.g., widget tests).
    } catch (error) {
      debugPrint('BookingRequestOverlayService dismissOverlay failed: $error');
    }
  }

  /// Returns and clears any booking request payload that launched the app from
  /// a notification tray tap or overlay card action.
  Future<BookingRequestOverlayEvent?> consumePendingPayload() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      final raw = await _channel.invokeMethod<dynamic>('consumePendingPayload');
      return _parseEvent(raw);
    } on MissingPluginException {
      return null;
    } catch (error) {
      debugPrint(
        'BookingRequestOverlayService consumePendingPayload failed: $error',
      );
      return null;
    }
  }

  BookingRequestOverlayEvent? _parseEvent(dynamic raw) {
    if (raw is! Map) return null;
    final payloadJson = raw['payload']?.toString();
    final actionRaw = raw['action']?.toString();
    final payload = BookingRequestNotificationPayload.fromJsonString(
      payloadJson,
    );
    if (payload == null) return null;
    return BookingRequestOverlayEvent(
      payload: payload,
      action: BookingRequestOverlayAction.fromString(actionRaw),
    );
  }

  @override
  void onClose() {
    _eventController.close();
    super.onClose();
  }
}
