import 'dart:async';

import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking_status.dart';
import 'package:naiyo/features/salon_owner/bookings/data/repository/owner_bookings_repository.dart';

/// GetX Controller managing Salon Owner Bookings tabs, live chair timer, and QR check-in/out.
class OwnerBookingsController extends GetxController {
  OwnerBookingsController({required this._repository});

  final OwnerBookingsRepository _repository;

  final RxList<OwnerBooking> bookings = <OwnerBooking>[].obs;
  final Rx<OwnerBookingsTab> selectedTab = OwnerBookingsTab.upcoming.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  Timer? _ticker;

  List<OwnerBooking> get liveBookings => bookings
      .where((b) => b.status == OwnerBookingStatus.live)
      .toList();

  List<OwnerBooking> get upcomingArrivals => bookings
      .where((b) => b.status == OwnerBookingStatus.upcoming)
      .toList();

  List<OwnerBooking> get historyBookings => bookings
      .where((b) => b.status == OwnerBookingStatus.completed)
      .toList();

  List<OwnerBooking> get cancelledBookings => bookings
      .where((b) => b.status == OwnerBookingStatus.cancelled)
      .toList();

  int get upcomingTotalCount =>
      liveBookings.length + upcomingArrivals.length;

  @override
  void onInit() {
    super.onInit();
    loadBookings();
  }

  Future<void> loadBookings() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getBookings();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: bookings.assignAll,
    );
  }

  void selectTab(OwnerBookingsTab tab) {
    selectedTab.value = tab;
  }

  void startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      var changed = false;
      final updated = bookings.map((b) {
        if (b.status == OwnerBookingStatus.live && b.remainingSeconds > 0) {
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

  Future<bool> createWalkInBooking({
    required String customerName,
    required String serviceName,
    required String barberName,
    required double price,
    int totalMinutes = 35,
  }) async {
    errorMessage.value = null;
    final result = await _repository.createWalkInBooking(
      customerName: customerName,
      serviceName: serviceName,
      barberName: barberName,
      price: price,
      totalMinutes: totalMinutes,
    );
    var ok = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (created) {
        bookings.insert(0, created);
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

  void _replaceBooking(OwnerBooking updated) {
    final next = bookings
        .map((b) => b.id == updated.id ? updated : b)
        .toList();
    bookings.assignAll(next);
  }

  @override
  void onClose() {
    stopTicker();
    super.onClose();
  }
}
