import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';

/// Manages the consumer Bookings screen tabs, search, reminder toggles, and cancellations.
class CustomerBookingsController extends GetxController
    with WidgetsBindingObserver {
  CustomerBookingsController({required this._repository});

  final CustomerBookingRepository _repository;

  final RxList<CustomerBookingItem> bookings = <CustomerBookingItem>[].obs;
  final Rx<CustomerBookingStatus> selectedTab =
      CustomerBookingStatus.upcoming.obs;
  final RxBool isSearching = false.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isPaying = false.obs;
  final RxnString errorMessage = RxnString();

  final TextEditingController searchController = TextEditingController();
  int _loadGeneration = 0;
  Worker? _reminderWorker;

  List<CustomerBookingItem> get filteredBookings {
    final tab = selectedTab.value;
    final query = searchQuery.value.trim().toLowerCase();

    return bookings.where((item) {
      if (tab == CustomerBookingStatus.upcoming) {
        final awaitingOrUpcoming =
            item.status == CustomerBookingStatus.upcoming ||
            item.status == CustomerBookingStatus.pending ||
            item.status == CustomerBookingStatus.timeProposed;
        if (!awaitingOrUpcoming) return false;
      } else if (tab == CustomerBookingStatus.cancelled) {
        final isCancelledOrNoShow =
            item.status == CustomerBookingStatus.cancelled ||
            item.status == CustomerBookingStatus.noShow;
        if (!isCancelledOrNoShow) return false;
      } else if (item.status != tab) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.studioName.toLowerCase().contains(query) ||
          item.address.toLowerCase().contains(query) ||
          item.serviceId.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _reminderWorker = ever<List<CustomerBookingItem>>(bookings, (items) {
      if (Get.isRegistered<AppointmentReminderService>()) {
        Get.find<AppointmentReminderService>().updateCustomerBookings(items);
      }
    });
    loadBookings();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      loadBookings();
    }
  }

  Future<void> loadBookings() async {
    final generation = ++_loadGeneration;
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getCustomerBookings();
    if (generation != _loadGeneration || isClosed) return;
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: bookings.assignAll,
    );
  }

  /// Applies an incoming push notification payload immediately so the Bookings
  /// tab reflects accept, reject/cancel, or new-time-proposal updates without
  /// waiting for the subsequent server fetch to complete.
  bool applyPushUpdate(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) {
    final lookup = _extractBookingLookup(data, title: title, body: body);
    final nextStatus = _resolveStatusFromPush(data, title: title, body: body);
    if (nextStatus == null) return false;

    final index = lookup == null ? -1 : _findBookingIndex(lookup);
    if (index == -1) return false;

    final current = bookings[index];
    final proposedDate = _readNonEmptyString(data, const [
      'proposedDateLabel',
      'proposed_date_label',
      'newDateLabel',
      'new_date_label',
    ]);
    final proposedTime = _readNonEmptyString(data, const [
      'proposedTimeSlot',
      'proposed_time_slot',
      'newTimeSlot',
      'new_time_slot',
    ]);
    final merchantNote = _readNonEmptyString(data, const [
      'merchantNote',
      'merchant_note',
      'note',
    ]);
    final cancelReason = _readNonEmptyString(data, const [
      'cancelReason',
      'cancel_reason',
      'declineReason',
      'decline_reason',
      'rejectionReason',
      'rejection_reason',
      'reason',
    ]);

    final assignedBarberName = _readNonEmptyString(data, const [
      'barberName',
      'barber_name',
    ]);

    final updated = switch (nextStatus) {
      CustomerBookingStatus.upcoming => current.copyWith(
          status: CustomerBookingStatus.upcoming,
          barberName: assignedBarberName ?? current.barberName,
          clearProposal: true,
        ),
      CustomerBookingStatus.cancelled => current.copyWith(
          status: CustomerBookingStatus.cancelled,
          remindMe: false,
          clearProposal: true,
          cancelReason: cancelReason ?? current.cancelReason,
        ),
      CustomerBookingStatus.noShow => current.copyWith(
          status: CustomerBookingStatus.noShow,
          remindMe: false,
          clearProposal: true,
          cancelReason: cancelReason ?? current.cancelReason,
          noShowMarkedAt: DateTime.now(),
          attendanceStatus: 'no_show',
        ),
      CustomerBookingStatus.timeProposed => current.copyWith(
          status: CustomerBookingStatus.timeProposed,
          proposedDateLabel: proposedDate ?? current.proposedDateLabel,
          proposedTimeSlot: proposedTime ?? current.proposedTimeSlot,
          merchantNote: merchantNote ?? current.merchantNote,
        ),
      CustomerBookingStatus.completed => current.copyWith(
          status: CustomerBookingStatus.completed,
          clearProposal: true,
        ),
      CustomerBookingStatus.pending => current.copyWith(
          status: CustomerBookingStatus.pending,
        ),
    };

    // Invalidate any older in-flight GET /bookings response so it cannot
    // overwrite this newer notification state with stale data.
    _loadGeneration++;
    _replaceBooking(updated);
    return true;
  }

  void selectTab(CustomerBookingStatus tab) {
    selectedTab.value = tab;
    if (!isLoading.value) {
      loadBookings();
    }
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      clearSearch();
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  Future<void> toggleRemindMe(CustomerBookingItem item, bool value) async {
    final result = await _repository.toggleRemindMe(
      bookingId: item.id,
      remindMe: value,
    );
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: _replaceBooking,
    );
  }

  Future<bool> respondToTimeProposal({
    required CustomerBookingItem item,
    required bool accept,
  }) async {
    final result = await _repository.respondToTimeProposal(
      bookingId: item.id,
      accept: accept,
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

  Future<bool> rescheduleBooking({
    required CustomerBookingItem item,
    required String dateLabel,
    required String timeSlot,
  }) async {
    final result = await _repository.rescheduleBooking(
      bookingId: item.id,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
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

  Future<bool> cancelBooking(CustomerBookingItem item) async {
    final result = await _repository.cancelBooking(item.id);
    var cancelled = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (updated) {
        _replaceBooking(updated);
        cancelled = true;
      },
    );
    return cancelled;
  }

  Future<bool> payForBooking({
    required CustomerBookingItem item,
    required String paymentMethod,
    String? promoCode,
  }) async {
    isPaying.value = true;
    errorMessage.value = null;
    final result = await _repository.payForBooking(
      bookingId: item.id,
      paymentMethod: paymentMethod,
      promoCode: promoCode,
    );
    isPaying.value = false;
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

  void _replaceBooking(CustomerBookingItem updated) {
    bookings.assignAll(
      bookings.map((b) => b.id == updated.id ? updated : b).toList(),
    );
  }

  int _findBookingIndex(String lookup) {
    final normalized = lookup.trim();
    if (normalized.isEmpty) return -1;
    final clean =
        normalized.startsWith('#') ? normalized.substring(1) : normalized;
    return bookings.indexWhere((b) {
      final code = b.serviceId.trim();
      final codeWithoutHash = code.startsWith('#') ? code.substring(1) : code;
      return b.id == normalized ||
          code.toLowerCase() == normalized.toLowerCase() ||
          codeWithoutHash.toLowerCase() == clean.toLowerCase();
    });
  }

  String? _readNonEmptyString(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  String? _extractBookingLookup(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) {
    final direct = _readNonEmptyString(data, const [
      'bookingId',
      'booking_id',
      'bookingCode',
      'booking_code',
      'serviceId',
      'service_id',
      'id',
    ]);
    if (direct != null) return direct;

    final combined = '${title ?? ''} ${body ?? ''}';
    final codeMatch = RegExp(r'#([A-Za-z0-9-]+)').firstMatch(combined);
    return codeMatch?.group(1);
  }

  CustomerBookingStatus? _resolveStatusFromPush(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) {
    final rawStatus = _readNonEmptyString(data, const [
      'status',
      'bookingStatus',
      'booking_status',
      'action',
      'event',
      'eventType',
      'event_type',
    ])?.toLowerCase();

    if (rawStatus != null) {
      if (rawStatus.contains('propos') ||
          rawStatus.contains('reschedul') ||
          rawStatus.contains('new_time') ||
          rawStatus.contains('counter')) {
        return CustomerBookingStatus.timeProposed;
      }
      if (rawStatus.contains('reject') ||
          rawStatus.contains('declin') ||
          rawStatus.contains('cancel')) {
        return CustomerBookingStatus.cancelled;
      }
      if (rawStatus.contains('accept') ||
          rawStatus.contains('confirm') ||
          rawStatus.contains('approv') ||
          rawStatus == 'upcoming') {
        return CustomerBookingStatus.upcoming;
      }
      if (rawStatus.contains('complet')) {
        return CustomerBookingStatus.completed;
      }
      if (rawStatus.contains('pending') || rawStatus.contains('request')) {
        return CustomerBookingStatus.pending;
      }
    }

    // Fallback when push payloads only carry notification text.
    final text = '${title ?? ''} ${body ?? ''}'.toLowerCase();
    if (text.contains('propos') ||
        text.contains('new time') ||
        text.contains('offered a new')) {
      return CustomerBookingStatus.timeProposed;
    }
    if (text.contains('rejected') ||
        text.contains('declined') ||
        text.contains('cancelled') ||
        text.contains('canceled')) {
      return CustomerBookingStatus.cancelled;
    }
    if (text.contains('accepted') ||
        text.contains('confirmed') ||
        text.contains('approved')) {
      return CustomerBookingStatus.upcoming;
    }
    return null;
  }

  @override
  void onClose() {
    _reminderWorker?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    searchController.dispose();
    super.onClose();
  }
}
