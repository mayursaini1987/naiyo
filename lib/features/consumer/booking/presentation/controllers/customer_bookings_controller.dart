import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';

/// Manages the consumer Bookings screen tabs, search, reminder toggles, and cancellations.
class CustomerBookingsController extends GetxController {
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
    loadBookings();
  }

  Future<void> loadBookings() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getCustomerBookings();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: bookings.assignAll,
    );
  }

  void selectTab(CustomerBookingStatus tab) {
    selectedTab.value = tab;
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

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
