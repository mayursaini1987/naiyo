import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';

class _FakeCustomerBookingRepository implements CustomerBookingRepository {
  _FakeCustomerBookingRepository(this.items);

  List<CustomerBookingItem> items;
  int getCustomerBookingsCalls = 0;
  Completer<Result<List<CustomerBookingItem>>>? pendingLoadCompleter;

  @override
  Future<Result<List<CustomerBookingItem>>> getCustomerBookings() {
    getCustomerBookingsCalls++;
    final completer = pendingLoadCompleter;
    if (completer != null) {
      pendingLoadCompleter = null;
      return completer.future;
    }
    return Future.value(Success(List<CustomerBookingItem>.from(items)));
  }

  @override
  Future<Result<CustomerBookingItem>> cancelBooking(String bookingId) =>
      throw UnimplementedError();

  @override
  Future<Result<BookingOptions>> getBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  }) => throw UnimplementedError();

  @override
  Future<Result<Map<String, dynamic>>> getStudioAvailability({
    required String studioId,
    String? date,
    String? staffId,
  }) => throw UnimplementedError();

  @override
  Future<Result<CustomerBookingItem>> payForBooking({
    required String bookingId,
    required String paymentMethod,
    String? promoCode,
  }) => throw UnimplementedError();

  @override
  Future<Result<CustomerBookingItem>> requestBooking({
    required String studioId,
    required String studioName,
    required String customerName,
    required String serviceId,
    required String serviceName,
    required String dateLabel,
    required String timeSlot,
    required String barberId,
    required String barberName,
    required double totalAmount,
    int totalMinutes = 45,
    String? paymentMethod,
    String? promoCode,
  }) => throw UnimplementedError();

  @override
  Future<Result<CustomerBookingItem>> rescheduleBooking({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
  }) => throw UnimplementedError();

  @override
  Future<Result<CustomerBookingItem>> respondToTimeProposal({
    required String bookingId,
    required bool accept,
  }) => throw UnimplementedError();

  @override
  Future<Result<CustomerBookingItem>> toggleRemindMe({
    required String bookingId,
    required bool remindMe,
  }) => throw UnimplementedError();
}

CustomerBookingItem _pendingBooking({
  String id = 'bk_101',
  String code = '#NYO-101',
}) {
  return CustomerBookingItem(
    id: id,
    serviceId: code,
    dateTimeLabel: 'Dec 28, 2026 - 4:00 PM',
    studioId: 'studio_1',
    studioName: 'Maison Noir',
    address: '142 Mercer St',
    imageAsset: '',
    serviceName: 'Haircut',
    barberName: 'Julien',
    dateLabel: 'Dec 28, 2026',
    timeSlot: '4:00 PM',
    totalAmount: 500,
    remindMe: true,
    status: CustomerBookingStatus.pending,
    isPaid: false,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  test('applyPushUpdate updates pending booking on positive accepted response', () async {
    final repo = _FakeCustomerBookingRepository([_pendingBooking()]);
    final controller = CustomerBookingsController(repository: repo);
    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    expect(controller.bookings.single.status, CustomerBookingStatus.pending);

    final updated = controller.applyPushUpdate({
      'bookingId': 'bk_101',
      'status': 'accepted',
    });

    expect(updated, isTrue);
    expect(controller.bookings.single.status, CustomerBookingStatus.upcoming);
    expect(controller.bookings.single.needsPayment, isTrue);
  });

  test('applyPushUpdate moves booking to cancelled on negative rejected response', () async {
    final repo = _FakeCustomerBookingRepository([_pendingBooking()]);
    final controller = CustomerBookingsController(repository: repo);
    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    final updated = controller.applyPushUpdate({
      'bookingId': 'bk_101',
      'status': 'rejected',
      'reason': 'Slot fully booked',
    });

    expect(updated, isTrue);
    expect(controller.bookings.single.status, CustomerBookingStatus.cancelled);
    expect(controller.bookings.single.cancelReason, 'Slot fully booked');
    expect(controller.bookings.single.remindMe, isFalse);
    expect(controller.filteredBookings, isEmpty);

    controller.selectTab(CustomerBookingStatus.cancelled);
    expect(controller.filteredBookings.length, 1);
  });

  test('applyPushUpdate updates booking to timeProposed with proposed slot and note', () async {
    final repo = _FakeCustomerBookingRepository([_pendingBooking()]);
    final controller = CustomerBookingsController(repository: repo);
    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    final updated = controller.applyPushUpdate({
      'bookingCode': 'NYO-101',
      'event': 'time_proposed',
      'proposedDateLabel': 'Dec 29, 2026',
      'proposedTimeSlot': '5:30 PM',
      'merchantNote': 'Stylist free at 5:30 PM',
    });

    expect(updated, isTrue);
    final item = controller.bookings.single;
    expect(item.status, CustomerBookingStatus.timeProposed);
    expect(item.proposedDateLabel, 'Dec 29, 2026');
    expect(item.proposedTimeSlot, '5:30 PM');
    expect(item.merchantNote, 'Stylist free at 5:30 PM');
  });

  test('stale in-flight loadBookings does not overwrite a newer push update', () async {
    final repo = _FakeCustomerBookingRepository([_pendingBooking()]);
    final controller = CustomerBookingsController(repository: repo);
    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    final staleCompleter = Completer<Result<List<CustomerBookingItem>>>();
    repo.pendingLoadCompleter = staleCompleter;

    final staleFuture = controller.loadBookings();
    controller.applyPushUpdate({
      'bookingId': 'bk_101',
      'status': 'accepted',
    });

    staleCompleter.complete(Success([_pendingBooking()]));
    await staleFuture;

    expect(controller.bookings.single.status, CustomerBookingStatus.upcoming);
  });

  test('applyPushUpdate falls back to notification title/body when status key is absent', () async {
    final repo = _FakeCustomerBookingRepository([_pendingBooking()]);
    final controller = CustomerBookingsController(repository: repo);
    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    final updated = controller.applyPushUpdate(
      const <String, dynamic>{},
      title: 'Booking Accepted',
      body: 'Your request #NYO-101 has been accepted by Maison Noir.',
    );

    expect(updated, isTrue);
    expect(controller.bookings.single.status, CustomerBookingStatus.upcoming);
  });

  test('app resume and switching to Bookings tab both refresh bookings', () async {
    final repo = _FakeCustomerBookingRepository([_pendingBooking()]);
    final bookingsController = Get.put<CustomerBookingsController>(
      CustomerBookingsController(repository: repo),
    );
    final shellController = CustomerShellController();
    await Future<void>.delayed(Duration.zero);

    final initialCalls = repo.getCustomerBookingsCalls;

    shellController.changeTab(2);
    await Future<void>.delayed(Duration.zero);
    expect(repo.getCustomerBookingsCalls, initialCalls + 1);

    bookingsController.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(repo.getCustomerBookingsCalls, initialCalls + 2);
  });
}
