import 'dart:async';

import 'package:get/get.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/booking_request_sound_service.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/studio_service_pricing.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/walk_in_client_lookup.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

/// GetX Controller managing Salon Merchant Bookings tabs, live chair timer, and QR check-in/out.
class MerchantBookingsController extends GetxController {
  MerchantBookingsController({required this._repository, this._soundService});

  final MerchantBookingsRepository _repository;
  final BookingRequestSoundService? _soundService;

  final RxList<MerchantBooking> bookings = <MerchantBooking>[].obs;
  final Rx<MerchantBookingsTab> selectedTab = MerchantBookingsTab.upcoming.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  Timer? _ticker;
  Worker? _reminderWorker;
  Set<String> _knownPendingRequestIds = <String>{};
  bool _hasLoadedBookings = false;

  List<MerchantBooking> get pendingRequests =>
      bookings.where((b) => b.status == MerchantBookingStatus.pending).toList();

  List<MerchantBooking> get liveBookings =>
      bookings.where((b) => b.status == MerchantBookingStatus.live).toList();

  List<MerchantBooking> get upcomingArrivals => bookings
      .where((b) => b.status == MerchantBookingStatus.upcoming)
      .toList();

  List<MerchantBooking> get historyBookings => bookings
      .where((b) => b.status == MerchantBookingStatus.completed)
      .toList();

  List<MerchantBooking> get noShowBookings => bookings
      .where((b) => b.status == MerchantBookingStatus.noShow)
      .toList();

  List<MerchantBooking> get cancelledBookings => bookings
      .where(
        (b) =>
            b.status == MerchantBookingStatus.cancelled ||
            b.status == MerchantBookingStatus.noShow,
      )
      .toList();

  int get upcomingTotalCount => liveBookings.length + upcomingArrivals.length;

  int get pendingRequestsCount => pendingRequests.length;

  @override
  void onInit() {
    super.onInit();
    _reminderWorker = ever<List<MerchantBooking>>(bookings, (items) {
      if (Get.isRegistered<AppointmentReminderService>()) {
        Get.find<AppointmentReminderService>().updateMerchantBookings(items);
      }
    });
    loadBookings();
  }

  Future<void> loadBookings({bool playSoundForNewRequests = true}) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getBookings();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (items) => _applyBookings(
        items,
        playSoundForNewRequests: playSoundForNewRequests,
      ),
    );
  }

  void _applyBookings(
    List<MerchantBooking> items, {
    required bool playSoundForNewRequests,
  }) {
    final pendingIds = items
        .where((b) => b.status == MerchantBookingStatus.pending)
        .map((b) => b.id)
        .toSet();
    final hasNewPendingRequest =
        _hasLoadedBookings &&
        pendingIds.any((id) => !_knownPendingRequestIds.contains(id));
    _knownPendingRequestIds = pendingIds;
    _hasLoadedBookings = true;
    bookings.assignAll(items);

    if (hasNewPendingRequest && playSoundForNewRequests) {
      _playNewBookingRequestSound();
    }
  }

  void _playNewBookingRequestSound() {
    final service =
        _soundService ??
        (Get.isRegistered<BookingRequestSoundService>()
            ? Get.find<BookingRequestSoundService>()
            : null);
    if (service == null) return;
    unawaited(service.play());
  }

  void selectTab(MerchantBookingsTab tab) {
    selectedTab.value = tab;
    if (!isLoading.value) {
      loadBookings();
    }
  }

  void startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      var changed = false;
      final updated = bookings.map((b) {
        if (b.status == MerchantBookingStatus.live && b.remainingSeconds > 0) {
          changed = true;
          return b.copyWith(remainingSeconds: b.remainingSeconds - 1);
        }
        return b;
      }).toList();
      if (changed) {
        bookings.assignAll(updated);
      }
    });
  }

  void stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<bool> acceptBooking(
    String bookingId, {
    String? barberId,
    String? barberName,
  }) async {
    errorMessage.value = null;
    final result = await _repository.acceptBooking(
      bookingId,
      barberId: barberId,
      barberName: barberName,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        if (Get.isRegistered<CustomerBookingsController>()) {
          Get.find<CustomerBookingsController>().loadBookings();
        }
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> rejectBooking({
    required String bookingId,
    String reason = 'Rejected by salon',
  }) async {
    errorMessage.value = null;
    final result = await _repository.rejectBooking(
      bookingId: bookingId,
      reason: reason,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> proposeNewTime({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
    String? note,
  }) async {
    errorMessage.value = null;
    final result = await _repository.proposeNewTime(
      bookingId: bookingId,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      note: note,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        final effective = updated.hasProposedTime
            ? updated
            : updated.copyWith(
                proposedDateLabel: dateLabel,
                proposedTimeSlot: timeSlot,
                merchantNote: note,
              );
        _replaceBooking(effective);
        bookings.refresh();
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> startSessionByQr(String bookingId) async {
    errorMessage.value = null;
    final result = await _repository.startSessionByQr(bookingId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> endSessionByQr(String bookingId) async {
    errorMessage.value = null;
    final result = await _repository.endSessionByQr(bookingId);
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  }) async {
    errorMessage.value = null;
    final result = await _repository.updateHistoryBooking(
      bookingId: bookingId,
      serviceName: serviceName,
      barberName: barberName,
      price: price,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        ok = true;
      },
    );
    return ok;
  }

  Future<List<ServiceCatalogCategory>> loadServiceCatalog() async {
    final result = await _repository.getServiceCatalog();
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (catalog) => catalog.categories,
    );
  }

  Future<List<MerchantServiceItem>> loadServices() async {
    final result = await _repository.getServices();
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (services) => services,
    );
  }

  Future<List<MerchantStaffMember>> loadStaff() async {
    final result = await _repository.getStaff();
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (staff) => staff,
    );
  }

  /// Fetches the latest bookings from the repository/database and refreshes
  /// the observable [bookings] list.
  Future<List<MerchantBooking>> fetchLatestBookings() async {
    final result = await _repository.getBookings();
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (items) {
        _applyBookings(items, playSoundForNewRequests: false);
        return items;
      },
    );
  }

  Future<StudioServicePricing> loadServicePrice({
    required String serviceId,
  }) async {
    final result = await _repository.getStudioServicePrice(
      studioId: _resolveStudioId(),
      serviceId: serviceId,
    );
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (pricing) => pricing,
    );
  }

  String? _resolveStudioId() {
    if (!Get.isRegistered<MerchantDashboardController>()) return null;
    final studioId = Get.find<MerchantDashboardController>()
        .dashboard
        .value
        ?.studioId
        .trim();
    if (studioId == null || studioId.isEmpty) return null;
    return studioId;
  }

  Future<WalkInClientLookup> findClientByPhoneNumber(String phoneNumber) async {
    final result = await _repository.getClientByPhoneNumber(phoneNumber);
    return result.fold(
      onFailure: (failure) => throw StateError(failure.message),
      onSuccess: (lookup) => lookup,
    );
  }

  Future<bool> createWalkInBooking({
    required String customerName,
    String? customerPhone,
    String? clientType,
    required String serviceName,
    required String barberName,
    required double price,
    DateTime? scheduledAt,
    int totalMinutes = 35,
    String studioServiceId = '',
    String masterServiceId = '',
  }) async {
    errorMessage.value = null;
    final result = await _repository.createWalkInBooking(
      customerName: customerName,
      customerPhone: customerPhone,
      clientType: clientType,
      serviceName: serviceName,
      barberName: barberName,
      price: price,
      scheduledAt: scheduledAt ?? DateTime.now(),
      totalMinutes: totalMinutes,
      studioServiceId: studioServiceId,
      masterServiceId: masterServiceId,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (created) {
        bookings.insert(0, created);
        if (Get.isRegistered<AppointmentReminderService>()) {
          unawaited(
            Get.find<AppointmentReminderService>()
                .scheduleReminderForMerchantBooking(created),
          );
        }
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> cancelBooking({
    required String bookingId,
    String reason = 'Cancelled by studio',
  }) async {
    errorMessage.value = null;
    final result = await _repository.cancelBooking(
      bookingId: bookingId,
      reason: reason,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        ok = true;
      },
    );
    return ok;
  }

  Future<bool> markNoShow({
    required String bookingId,
    String reason = 'Marked as No-Show (no QR scan)',
  }) async {
    errorMessage.value = null;
    final result = await _repository.markNoShow(
      bookingId: bookingId,
      reason: reason,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        if (Get.isRegistered<CustomerBookingsController>()) {
          Get.find<CustomerBookingsController>().loadBookings();
        }
        ok = true;
      },
    );
    return ok;
  }

  void _replaceBooking(MerchantBooking updated) {
    final next = bookings.map((b) => b.id == updated.id ? updated : b).toList();
    bookings.assignAll(next);
  }

  @override
  void onClose() {
    _reminderWorker?.dispose();
    stopTicker();
    super.onClose();
  }
}
