import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/studio_service_pricing.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/walk_in_client_lookup.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/utils/stylist_assignment_validator.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/merchant_bookings_view.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

class _FakeBookingsRepository implements MerchantBookingsRepository {
  _FakeBookingsRepository({
    required this.staff,
    required this.bookings,
  });

  List<MerchantStaffMember> staff;
  List<MerchantBooking> bookings;
  int acceptCallCount = 0;

  @override
  Future<Result<List<MerchantBooking>>> getBookings() async =>
      Success(List<MerchantBooking>.unmodifiable(bookings));

  @override
  Future<Result<List<MerchantStaffMember>>> getStaff() async =>
      Success(List<MerchantStaffMember>.unmodifiable(staff));

  @override
  Future<Result<MerchantBooking>> acceptBooking(
    String bookingId, {
    String? barberId,
    String? barberName,
  }) async {
    acceptCallCount++;
    final current = bookings.firstWhere((b) => b.id == bookingId);
    final updated = current.copyWith(
      status: MerchantBookingStatus.upcoming,
      barberId: barberId,
      barberName: barberName,
    );
    bookings = bookings.map((b) => b.id == bookingId ? updated : b).toList();
    return Success(updated);
  }

  @override
  Future<Result<MerchantBooking>> cancelBooking({
    required String bookingId,
    required String reason,
  }) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> createWalkInBooking({
    required String customerName,
    String? customerPhone,
    String? clientType,
    required String serviceName,
    required String barberName,
    required double price,
    DateTime? scheduledAt,
    required int totalMinutes,
    String? studioServiceId,
    String? masterServiceId,
  }) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> endSessionByQr(String bookingId) async =>
      const ResultError(ServerFailure('unused'));

  @override
  Future<Result<WalkInClientLookup>> getClientByPhoneNumber(
    String phoneNumber,
  ) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<ServiceCatalog>> getServiceCatalog() async =>
      const ResultError(ServerFailure('unused'));

  @override
  Future<Result<List<MerchantServiceItem>>> getServices() async =>
      const ResultError(ServerFailure('unused'));

  @override
  Future<Result<StudioServicePricing>> getStudioServicePrice({
    String? studioId,
    required String serviceId,
  }) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> proposeNewTime({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
    String? note,
  }) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> rejectBooking({
    required String bookingId,
    String reason = 'Rejected by salon',
  }) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> startSessionByQr(String bookingId) async =>
      const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  }) async => const ResultError(ServerFailure('unused'));

  @override
  Future<Result<MerchantBooking>> markNoShow({required String bookingId, String reason = 'Marked as No-Show (no QR scan)'}) {
    // TODO: implement markNoShow
    throw UnimplementedError();
  }
}

MerchantStaffMember _staff({
  required String id,
  required String name,
  String shiftLabel = '10:00 AM – 7:00 PM',
  bool isOnFloor = true,
}) {
  return MerchantStaffMember(
    id: id,
    name: name,
    roleDesignation: 'Stylist',
    specialty: 'Haircut',
    experienceYears: 4,
    rating: 4.8,
    shiftLabel: shiftLabel,
    isOnFloor: isOnFloor,
    isIdVerified: true,
    isSelfieVerified: true,
  );
}

void main() {
  tearDown(Get.reset);

  group('StylistAssignmentValidator', () {
    final now = DateTime(2026, 12, 27, 10, 0);

    final request = MerchantBooking(
      id: 'req_1',
      bookingCode: '#NYO-9001',
      customerName: 'Kabir Rao',
      serviceName: 'Haircut',
      barberName: 'Any',
      timeLabel: 'Mon, Dec 28 · 11:30 AM',
      dateLabel: 'Mon, Dec 28',
      timeSlot: '11:30 AM',
      price: 500,
      status: MerchantBookingStatus.pending,
      totalMinutes: 45,
    );

    test('returns available when stylist is on floor, in shift, and unbooked', () {
      final elena = _staff(id: 's_1', name: 'Elena V.');
      final result = StylistAssignmentValidator.validate(
        booking: request,
        stylist: elena,
        latestStaff: [elena],
        latestBookings: [request],
        now: now,
      );
      expect(result.isValid, isTrue);
      expect(result.status, StylistAvailabilityStatus.available);
      expect(result.resolvedStaff?.id, 's_1');
    });

    test('blocks when stylist is removed from latest staff list', () {
      final elena = _staff(id: 's_1', name: 'Elena V.');
      final result = StylistAssignmentValidator.validate(
        booking: request,
        stylist: elena,
        latestStaff: const [],
        latestBookings: [request],
        now: now,
      );
      expect(result.isValid, isFalse);
      expect(result.status, StylistAvailabilityStatus.notFound);
    });

    test('blocks when stylist is off floor', () {
      final elena = _staff(id: 's_1', name: 'Elena V.', isOnFloor: false);
      final result = StylistAssignmentValidator.validate(
        booking: request,
        stylist: elena,
        latestStaff: [elena],
        latestBookings: [request],
        now: now,
      );
      expect(result.isValid, isFalse);
      expect(result.status, StylistAvailabilityStatus.offFloor);
    });

    test('blocks when booking date/time is in the past', () {
      final pastRequest = MerchantBooking(
        id: 'req_past',
        bookingCode: '#NYO-9002',
        customerName: 'Past Client',
        serviceName: 'Haircut',
        barberName: 'Any',
        timeLabel: 'Today · 9:00 AM',
        dateLabel: 'Today',
        timeSlot: '9:00 AM',
        price: 500,
        status: MerchantBookingStatus.pending,
        totalMinutes: 30,
      );
      final elena = _staff(id: 's_1', name: 'Elena V.');
      final result = StylistAssignmentValidator.validate(
        booking: pastRequest,
        stylist: elena,
        latestStaff: [elena],
        latestBookings: [pastRequest],
        now: now,
      );
      expect(result.isValid, isFalse);
      expect(result.status, StylistAvailabilityStatus.pastTime);
    });

    test('blocks when booking falls outside stylist shift', () {
      final marcus = _staff(
        id: 's_2',
        name: 'Marcus C.',
        shiftLabel: '12:00 PM – 9:00 PM',
      );
      final result = StylistAssignmentValidator.validate(
        booking: request,
        stylist: marcus,
        latestStaff: [marcus],
        latestBookings: [request],
        now: now,
      );
      expect(result.isValid, isFalse);
      expect(result.status, StylistAvailabilityStatus.offShift);
    });

    test('blocks when stylist has an overlapping upcoming booking', () {
      final elena = _staff(id: 's_1', name: 'Elena V.');
      final conflict = MerchantBooking(
        id: 'bk_conflict',
        bookingCode: '#NYO-8888',
        customerName: 'Meera Iyer',
        serviceName: 'Skin Fade',
        barberId: 's_1',
        barberName: 'Elena V.',
        timeLabel: 'Tomorrow · 11:45 AM',
        price: 380,
        status: MerchantBookingStatus.upcoming,
        totalMinutes: 30,
      );
      final result = StylistAssignmentValidator.validate(
        booking: request,
        stylist: elena,
        latestStaff: [elena],
        latestBookings: [request, conflict],
        now: now,
      );
      expect(result.isValid, isFalse);
      expect(result.status, StylistAvailabilityStatus.conflict);
      expect(result.conflictingBooking?.id, 'bk_conflict');
    });

    test('ignores cancelled bookings when checking conflicts', () {
      final elena = _staff(id: 's_1', name: 'Elena V.');
      final cancelled = MerchantBooking(
        id: 'bk_cancelled',
        bookingCode: '#NYO-8889',
        customerName: 'Liam Parker',
        serviceName: 'Skin Fade',
        barberId: 's_1',
        barberName: 'Elena V.',
        timeLabel: 'Tomorrow · 11:30 AM',
        price: 380,
        status: MerchantBookingStatus.cancelled,
        totalMinutes: 45,
      );
      final result = StylistAssignmentValidator.validate(
        booking: request,
        stylist: elena,
        latestStaff: [elena],
        latestBookings: [request, cancelled],
        now: now,
      );
      expect(result.isValid, isTrue);
    });
  });

  testWidgets(
    'Assign & Accept re-validates live DB availability at click time and blocks if stylist became unavailable',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final scheduled = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        14,
        0,
      );

      final request = MerchantBooking(
        id: 'req_live_check',
        bookingCode: '#NYO-7777',
        customerName: 'Ananya Verma',
        serviceName: 'Haircut',
        barberName: 'Any',
        timeLabel: 'Tomorrow · 2:00 PM',
        scheduledAt: scheduled,
        price: 600,
        status: MerchantBookingStatus.pending,
        totalMinutes: 45,
      );

      final elena = _staff(id: 's_elena', name: 'Elena V.');
      final julien = _staff(id: 's_julien', name: 'Julien M.');

      final repo = _FakeBookingsRepository(
        staff: [elena, julien],
        bookings: [request],
      );
      final controller = MerchantBookingsController(repository: repo);
      Get.put<MerchantBookingsRepository>(repo);
      Get.put<MerchantBookingsController>(controller);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(412, 920),
          minTextAdapt: true,
          splitScreenMode: true,
          fontSizeResolver: FontSizeResolvers.radius,
          builder: (_, _) => GetMaterialApp(
            theme: AppTheme.light,
            home: const MerchantBookingsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      controller.selectTab(MerchantBookingsTab.requests);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Assign & Accept'));
      await tester.pumpAndSettle();

      expect(find.text('Assign a Stylist'), findsOneWidget);
      expect(find.text('Available'), findsNWidgets(2));

      // Select Elena V. while she appears available.
      await tester.tap(find.text('Elena V.').last);
      await tester.pumpAndSettle();

      // Simulate another booking taking Elena V.'s slot in the DB before click.
      repo.bookings = [
        ...repo.bookings,
        MerchantBooking(
          id: 'bk_race',
          bookingCode: '#NYO-7778',
          customerName: 'Race Client',
          serviceName: 'Beard Trim',
          barberId: 's_elena',
          barberName: 'Elena V.',
          timeLabel: 'Tomorrow · 2:15 PM',
          scheduledAt: scheduled.add(const Duration(minutes: 15)),
          price: 300,
          status: MerchantBookingStatus.upcoming,
          totalMinutes: 30,
        ),
      ];

      // Click Assign & Accept — must block and keep the sheet open.
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Assign & Accept').last,
      );
      await tester.pumpAndSettle();

      expect(repo.acceptCallCount, 0);
      expect(find.text('Assign a Stylist'), findsOneWidget);
      expect(find.text('Booked'), findsOneWidget);
      expect(find.textContaining('Elena V. is already booked'), findsWidgets);

      // Now select Julien M. (still available) and click Assign & Accept.
      await tester.tap(find.text('Julien M.').last);
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Assign & Accept').last,
      );
      await tester.pumpAndSettle();

      expect(repo.acceptCallCount, 1);
      final updated = controller.bookings.firstWhere(
        (b) => b.id == 'req_live_check',
      );
      expect(updated.status, MerchantBookingStatus.upcoming);
      expect(updated.barberName, 'Julien M.');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}
