import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/services/booking_request_overlay_service.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/core/widgets/booking_request_popup.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/assign_stylist_sheet.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/controllers/merchant_shell_controller.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
import 'package:naiyo/features/shared/bookings/presentation/widgets/booking_services_row.dart';

/// Coordinates displaying [BookingRequestPopup] and executing its actions
/// across foreground push arrivals, notification tray taps, and native
/// "Display Over Other Apps" overlay button clicks.
class BookingRequestPopupCoordinator extends GetxService {
  BookingRequestPopupCoordinator({
    required this._overlayService,
  });

  final BookingRequestOverlayService _overlayService;
  StreamSubscription<BookingRequestOverlayEvent>? _overlayEventsSub;
  String? _openDedupKey;
  BookingRequestOverlayEvent? _deferredEvent;

  @override
  void onInit() {
    super.onInit();
    _overlayService.attachChannelHandler();
    _overlayEventsSub = _overlayService.events.listen(_handleOverlayEvent);
    unawaited(_consumeLaunchPayload());
  }

  Future<void> _consumeLaunchPayload() async {
    final event = await _overlayService.consumePendingPayload();
    if (event != null) {
      await _handleOverlayEvent(event);
    }
  }

  /// Handles a new booking request notification received while the app is open.
  ///
  /// When "Display Over Other Apps" permission is granted, opens the popup
  /// directly. When denied, does not auto-popup; tapping the notification in
  /// the tray calls [openFromNotificationTap] to display the same popup.
  Future<bool> handleForegroundBookingRequest(
    BookingRequestNotificationPayload payload,
  ) async {
    final hasOverlayPermission = await _overlayService.canDrawOverlays();
    if (!hasOverlayPermission) {
      return false;
    }
    return showPopup(payload, showOverlayPermissionHint: false);
  }

  /// Opens the booking request popup explicitly because the user tapped the
  /// notification in the notification tray (works even when Display Over Other
  /// Apps permission is denied).
  Future<bool> openFromNotificationTap(
    BookingRequestNotificationPayload payload,
  ) async {
    await _overlayService.dismissOverlay();
    final hasOverlayPermission = await _overlayService.canDrawOverlays();
    return showPopup(
      payload,
      showOverlayPermissionHint: !hasOverlayPermission,
    );
  }

  /// Executes any deferred event once the merchant shell / navigator is ready.
  Future<void> flushDeferredEvent() async {
    final event = _deferredEvent;
    if (event == null || Get.context == null) return;
    _deferredEvent = null;
    await _handleOverlayEvent(event);
  }

  Future<void> _handleOverlayEvent(BookingRequestOverlayEvent event) async {
    await _overlayService.dismissOverlay();

    if (Get.context == null) {
      _deferredEvent = event;
      return;
    }

    switch (event.action) {
      case BookingRequestOverlayAction.view:
        await openFromNotificationTap(event.payload);
      case BookingRequestOverlayAction.accept:
        await _executeAccept(event.payload);
      case BookingRequestOverlayAction.reject:
        await _executeReject(event.payload);
      case BookingRequestOverlayAction.propose:
        await _openRequestsTabAndFocus(event.payload);
    }
  }

  /// Displays the in-app [BookingRequestPopup] card dialog.
  Future<bool> showPopup(
    BookingRequestNotificationPayload payload, {
    required bool showOverlayPermissionHint,
  }) async {
    if (Get.context == null) {
      _deferredEvent = BookingRequestOverlayEvent(
        payload: payload,
        action: BookingRequestOverlayAction.view,
      );
      return false;
    }

    final enrichedPayload = _enrichPayloadFromBookings(payload);
    if (_openDedupKey == enrichedPayload.dedupKey &&
        (Get.isDialogOpen ?? false)) {
      return false;
    }

    _openDedupKey = enrichedPayload.dedupKey;
    unawaited(
      Get.dialog<void>(
        BookingRequestPopup(
          payload: enrichedPayload,
          showOverlayPermissionHint: showOverlayPermissionHint,
          onEnableOverlayPermission: () {
            unawaited(_overlayService.requestOverlayPermission());
          },
          onDismiss: () {
            if (Get.isDialogOpen ?? false) Get.back<void>();
          },
          onAccept: () {
            if (Get.isDialogOpen ?? false) Get.back<void>();
            unawaited(_executeAccept(enrichedPayload));
          },
          onReject: () {
            if (Get.isDialogOpen ?? false) Get.back<void>();
            unawaited(_executeReject(enrichedPayload));
          },
          onProposeNewTime: () {
            if (Get.isDialogOpen ?? false) Get.back<void>();
            unawaited(_openRequestsTabAndFocus(enrichedPayload));
          },
        ),
        barrierDismissible: true,
      ).whenComplete(() {
        if (_openDedupKey == enrichedPayload.dedupKey) {
          _openDedupKey = null;
        }
      }),
    );
    return true;
  }

  BookingRequestNotificationPayload _enrichPayloadFromBookings(
    BookingRequestNotificationPayload payload,
  ) {
    if (!Get.isRegistered<MerchantBookingsController>()) return payload;
    final bookings = Get.find<MerchantBookingsController>().bookings;
    final id = payload.bookingId.trim();
    final code = payload.bookingCode.trim();
    final customer = payload.customerName.trim().toLowerCase();
    final service = payload.serviceName.trim().toLowerCase();

    MerchantBooking? matched;
    for (final item in bookings) {
      if ((id.isNotEmpty && item.id == id) ||
          (code.isNotEmpty && code != 'NEW' && item.bookingCode == code)) {
        matched = item;
        break;
      }
    }
    if (matched == null &&
        customer.isNotEmpty &&
        customer != 'new client' &&
        service.isNotEmpty &&
        service != 'booking request') {
      for (final item in bookings) {
        if (item.customerName.trim().toLowerCase() == customer &&
            item.serviceName.trim().toLowerCase() == service) {
          matched = item;
          break;
        }
      }
    }
    if (matched == null) return payload;

    final hasRealCustomer =
        payload.customerName.trim().isNotEmpty &&
        payload.customerName.trim().toLowerCase() != 'new client';
    final hasRealService =
        payload.serviceName.trim().isNotEmpty &&
        payload.serviceName.trim().toLowerCase() != 'booking request' &&
        payload.serviceName.trim() != payload.body.trim();
    final matchedServices = parseBookingServiceNames(matched.serviceName);
    final payloadServices = parseBookingServiceNames(payload.serviceName);
    final shouldUseMatchedServices =
        !hasRealService || matchedServices.length > payloadServices.length;
    final hasRealTime = payload.displayTimeLabel != 'See details';

    return BookingRequestNotificationPayload(
      bookingId: payload.bookingId.trim().isNotEmpty
          ? payload.bookingId
          : matched.id,
      bookingCode:
          (payload.bookingCode.trim().isNotEmpty &&
              payload.bookingCode.trim() != 'NEW')
          ? payload.bookingCode
          : matched.bookingCode,
      customerName: hasRealCustomer
          ? payload.customerName
          : matched.customerName,
      serviceName: shouldUseMatchedServices
          ? matched.serviceName
          : payload.serviceName,
      serviceCategory: payload.serviceCategory.trim().isNotEmpty
          ? payload.serviceCategory
          : (matched.serviceCategory ?? ''),
      barberName: payload.barberName.trim().isNotEmpty
          ? payload.barberName
          : matched.barberName,
      dateLabel: hasRealTime
          ? payload.dateLabel
          : (matched.dateLabel ?? ''),
      timeSlot: hasRealTime ? payload.timeSlot : (matched.timeSlot ?? ''),
      timeLabel: hasRealTime ? payload.timeLabel : matched.timeLabel,
      price: payload.price > 0 ? payload.price : matched.price,
      title: payload.title,
      body: payload.body,
      rawDataJson: payload.rawDataJson,
    );
  }

  Future<void> _executeAccept(BookingRequestNotificationPayload payload) async {
    final booking = _resolveBooking(payload);
    if (!Get.isRegistered<MerchantBookingsController>()) {
      AppToast.error('Unable to accept booking request right now.');
      return;
    }
    final controller = Get.find<MerchantBookingsController>();
    if (isAnyStylistSelection(booking.barberName)) {
      final context = Get.context;
      if (context == null) {
        _deferredEvent = BookingRequestOverlayEvent(
          payload: payload,
          action: BookingRequestOverlayAction.accept,
        );
        return;
      }
      await showAssignStylistSheet(
        context: context,
        booking: booking,
        loadStaff: controller.loadStaff,
        loadBookings: controller.fetchLatestBookings,
        onAssignAndAccept: (staff) => controller.acceptBooking(
          booking.id,
          barberId: staff.id,
          barberName: staff.name,
        ),
        getErrorMessage: () => controller.errorMessage.value,
      );
      return;
    }
    final ok = await controller.acceptBooking(booking.id);
    if (ok) {
      AppToast.success(
        '${booking.customerName}\'s booking accepted and added to Upcoming.',
      );
    } else {
      AppToast.error(
        controller.errorMessage.value ?? 'Unable to accept booking request.',
      );
    }
  }

  Future<void> _executeReject(BookingRequestNotificationPayload payload) async {
    final booking = _resolveBooking(payload);
    if (!Get.isRegistered<MerchantBookingsController>() ||
        Get.context == null) {
      await _openRequestsTabAndFocus(payload);
      return;
    }

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Reject Booking Request?'),
        content: Text(
          'Reject ${booking.customerName} (${booking.bookingCode})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('Reject Request'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final controller = Get.find<MerchantBookingsController>();
    final ok = await controller.rejectBooking(bookingId: booking.id);
    if (ok) {
      AppToast.success('Booking request rejected.');
    } else {
      AppToast.error(
        controller.errorMessage.value ?? 'Unable to reject booking request.',
      );
    }
  }

  Future<void> _openRequestsTabAndFocus(
    BookingRequestNotificationPayload payload,
  ) async {
    if (Get.isRegistered<MerchantShellController>()) {
      Get.find<MerchantShellController>().changeTab(1);
    }
    if (Get.isRegistered<MerchantBookingsController>()) {
      final controller = Get.find<MerchantBookingsController>();
      controller.selectTab(MerchantBookingsTab.requests);
      await controller.loadBookings(playSoundForNewRequests: false);
    }
  }

  MerchantBooking _resolveBooking(BookingRequestNotificationPayload payload) {
    if (Get.isRegistered<MerchantBookingsController>()) {
      final bookings = Get.find<MerchantBookingsController>().bookings;
      final id = payload.bookingId.trim();
      final code = payload.bookingCode.trim();
      for (final item in bookings) {
        if ((id.isNotEmpty && item.id == id) ||
            (code.isNotEmpty && item.bookingCode == code)) {
          return item;
        }
      }
    }
    return payload.toMerchantBooking();
  }

  @override
  void onClose() {
    _overlayEventsSub?.cancel();
    super.onClose();
  }
}
