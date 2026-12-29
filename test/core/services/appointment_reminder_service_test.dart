import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/appointment_reminder_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/widgets/upcoming_appointment_popup.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';

void main() {
  group('AppointmentReminderService.parseBookingStartTime', () {
    final now = DateTime(2026, 12, 28, 15, 0);

    test('prefers explicit scheduledAt when provided', () {
      final explicit = DateTime(2026, 12, 28, 15, 12);
      final parsed = AppointmentReminderService.parseBookingStartTime(
        scheduledAt: explicit,
        dateLabel: '01 Jan 2027',
        timeSlot: '09:00 AM',
        referenceTime: now,
      );
      expect(parsed, explicit.toLocal());
    });

    test('parses standard dateLabel and 12-hour timeSlot', () {
      final parsed = AppointmentReminderService.parseBookingStartTime(
        dateLabel: '28 Dec 2026',
        timeSlot: '03:15 PM',
        referenceTime: now,
      );
      expect(parsed, DateTime(2026, 12, 28, 15, 15));
    });

    test('parses Today and weekday-prefixed date labels', () {
      expect(
        AppointmentReminderService.parseBookingStartTime(
          dateLabel: 'Today',
          timeSlot: '4:30 PM',
          referenceTime: now,
        ),
        DateTime(2026, 12, 28, 16, 30),
      );
      expect(
        AppointmentReminderService.parseBookingStartTime(
          dateLabel: 'Mon, Dec 28, 2026',
          timeSlot: '15:10',
          referenceTime: now,
        ),
        DateTime(2026, 12, 28, 15, 10),
      );
    });

    test('falls back to combined dateTimeLabel', () {
      final parsed = AppointmentReminderService.parseBookingStartTime(
        dateTimeLabel: '28 Dec 2026 - 03:14 PM',
        referenceTime: now,
      );
      expect(parsed, DateTime(2026, 12, 28, 15, 14));
    });
  });

  group('AppointmentReminderService reminder window', () {
    final now = DateTime(2026, 12, 28, 15, 0);

    CustomerBookingItem consumerBooking({
      required String id,
      required DateTime? scheduledAt,
      CustomerBookingStatus status = CustomerBookingStatus.upcoming,
      String code = '#NYO-101',
    }) {
      return CustomerBookingItem(
        id: id,
        serviceId: code,
        dateTimeLabel: '28 Dec 2026 - 03:15 PM',
        studioId: 'st-1',
        studioName: 'Royal Cuts',
        address: '12 MG Road',
        imageAsset: '',
        serviceName: 'Classic Haircut',
        serviceCategory: 'Hair',
        barberName: 'Aarav',
        dateLabel: '28 Dec 2026',
        timeSlot: '03:15 PM',
        totalAmount: 450,
        remindMe: true,
        status: status,
        isPaid: true,
        paymentMethod: 'UPI',
        scheduledAt: scheduledAt,
        totalMinutes: 45,
      );
    }

    MerchantBooking merchantBooking({
      required String id,
      required DateTime? scheduledAt,
      MerchantBookingStatus status = MerchantBookingStatus.upcoming,
      String code = '#NYO-202',
    }) {
      return MerchantBooking(
        id: id,
        bookingCode: code,
        customerName: 'Riya Sharma',
        serviceName: 'Hair Spa',
        serviceCategory: 'Care',
        barberName: 'Kabir',
        timeLabel: '28 Dec 2026 - 03:10 PM',
        dateLabel: '28 Dec 2026',
        timeSlot: '03:10 PM',
        scheduledAt: scheduledAt,
        price: 1200,
        status: status,
        chairLabel: 'Chair 2',
        totalMinutes: 60,
        isPrepaid: false,
      );
    }

    test('triggers once for the earliest upcoming consumer booking within 15 mins', () async {
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyUserRole, 'consumer');
      final shown = <UpcomingAppointmentDetails>[];

      final service = AppointmentReminderService(
        storageService: storage,
        nowProvider: () => now,
        onShowPopup: shown.add,
      );

      service.updateCustomerBookings([
        consumerBooking(
          id: 'too-far',
          scheduledAt: now.add(const Duration(minutes: 20)),
        ),
        consumerBooking(
          id: 'past',
          scheduledAt: now.subtract(const Duration(minutes: 2)),
        ),
        consumerBooking(
          id: 'pending',
          scheduledAt: now.add(const Duration(minutes: 5)),
          status: CustomerBookingStatus.pending,
        ),
        consumerBooking(
          id: 'later-in-window',
          scheduledAt: now.add(const Duration(minutes: 15)),
        ),
        consumerBooking(
          id: 'earliest-in-window',
          scheduledAt: now.add(const Duration(minutes: 8)),
        ),
      ]);

      expect(shown.length, 1);
      expect(shown.first.id, 'earliest-in-window');
      expect(shown.first.isMerchant, isFalse);

      // Re-checking does not show the same reminder again.
      expect(service.checkAndShowReminder(), isTrue);
      expect(shown.length, 2);
      expect(shown.last.id, 'later-in-window');

      // No more due unshown reminders.
      expect(service.checkAndShowReminder(), isFalse);
      service.onClose();
    });

    test('triggers for merchant bookings within 15 mins and respects persistence', () async {
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyUserRole, 'merchant');
      final shown = <UpcomingAppointmentDetails>[];

      final service = AppointmentReminderService(
        storageService: storage,
        nowProvider: () => now,
        onShowPopup: shown.add,
      );

      final due = merchantBooking(
        id: 'm-1',
        scheduledAt: now.add(const Duration(minutes: 12)),
      );
      service.updateMerchantBookings([due]);

      expect(shown.length, 1);
      expect(shown.first.id, 'm-1');
      expect(shown.first.isMerchant, isTrue);
      expect(shown.first.customerName, 'Riya Sharma');
      expect(shown.first.chairLabel, 'Chair 2');

      // A fresh service instance backed by the same storage must not repeat it.
      final shown2 = <UpcomingAppointmentDetails>[];
      final restarted = AppointmentReminderService(
        storageService: storage,
        nowProvider: () => now,
        onShowPopup: shown2.add,
      );
      restarted.updateMerchantBookings([due]);
      expect(shown2, isEmpty);

      // Rescheduling to a new start time triggers again.
      restarted.updateMerchantBookings([
        due.copyWith(scheduledAt: now.add(const Duration(minutes: 14))),
      ]);
      expect(shown2.length, 1);

      service.onClose();
      restarted.onClose();
    });
  });

  group('UpcomingAppointmentPopup widget', () {
    Widget wrapPopup(Widget child) {
      return ScreenUtilInit(
        designSize: const Size(412, 920),
        builder: (_, _) => MaterialApp(home: Scaffold(body: child)),
      );
    }

    testWidgets('renders all consumer booking details', (tester) async {
      var dismissed = false;
      var viewed = false;
      final now = DateTime(2026, 12, 28, 15, 0);
      final details = UpcomingAppointmentDetails(
        id: 'c-1',
        bookingCode: '#NYO-5555',
        isMerchant: false,
        scheduledAt: now.add(const Duration(minutes: 15)),
        studioName: 'Velvet Studio',
        serviceName: 'Beard Trim',
        serviceCategory: 'Grooming',
        barberName: 'Rohan',
        dateLabel: '28 Dec 2026',
        timeSlot: '03:15 PM',
        durationMinutes: 30,
        address: '45 Park Street',
        totalAmount: 350,
        isPaid: true,
        paymentMethod: 'UPI',
      );

      await tester.pumpWidget(
        wrapPopup(
          UpcomingAppointmentPopup(
            appointment: details,
            now: now,
            onDismiss: () => dismissed = true,
            onViewBookings: () => viewed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Starting in 15 mins'), findsOneWidget);
      expect(find.text('Upcoming Appointment'), findsOneWidget);
      expect(find.text('Booking ID: #NYO-5555'), findsOneWidget);
      expect(find.text('Velvet Studio'), findsOneWidget);
      expect(find.text('Beard Trim (Grooming)'), findsOneWidget);
      expect(find.text('Rohan'), findsOneWidget);
      expect(find.text('28 Dec 2026'), findsOneWidget);
      expect(find.text('03:15 PM · 30 min'), findsOneWidget);
      expect(find.text('45 Park Street'), findsOneWidget);
      expect(find.text('₹350 · Paid · UPI'), findsOneWidget);

      await tester.tap(find.text('Got it'));
      expect(dismissed, isTrue);

      await tester.tap(find.text('View Bookings'));
      expect(viewed, isTrue);
    });

    testWidgets('renders all merchant booking details', (tester) async {
      final now = DateTime(2026, 12, 28, 15, 0);
      final details = UpcomingAppointmentDetails(
        id: 'm-1',
        bookingCode: '#NYO-7777',
        isMerchant: true,
        scheduledAt: now.add(const Duration(minutes: 10)),
        customerName: 'Ananya Verma',
        serviceName: 'Global Color',
        barberName: 'Meera',
        dateLabel: '28 Dec 2026',
        timeSlot: '03:10 PM',
        durationMinutes: 90,
        chairLabel: 'Chair 4',
        totalAmount: 2499,
        isPaid: false,
      );

      await tester.pumpWidget(
        wrapPopup(
          UpcomingAppointmentPopup(
            appointment: details,
            now: now,
            onDismiss: () {},
            onViewBookings: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Starting in 10 mins'), findsOneWidget);
      expect(find.text('Next client arrives soon'), findsOneWidget);
      expect(find.text('Booking ID: #NYO-7777'), findsOneWidget);
      expect(find.text('Ananya Verma'), findsOneWidget);
      expect(find.text('Global Color'), findsOneWidget);
      expect(find.text('Meera'), findsOneWidget);
      expect(find.text('03:10 PM · 90 min'), findsOneWidget);
      expect(find.text('Chair 4'), findsOneWidget);
      expect(find.text('₹2499 · Payment due'), findsOneWidget);
    });
  });

  group('Server-pushed 15-min reminder payload', () {
    final now = DateTime(2026, 12, 28, 15, 0);

    test('parses consumer and merchant push payloads and deduplicates with local timer', () async {
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyUserRole, 'consumer');
      final shown = <UpcomingAppointmentDetails>[];

      final service = AppointmentReminderService(
        storageService: storage,
        nowProvider: () => now,
        onShowPopup: shown.add,
      );

      final scheduledAt = DateTime.utc(2026, 12, 28, 9, 45);
      final pushData = <String, dynamic>{
        'event': 'booking_reminder_15m',
        'role': 'consumer',
        'bookingId': 'bk-100',
        'bookingCode': 'NYO-100',
        'scheduledAt': scheduledAt.toIso8601String(),
        'studioName': 'Studio Luxe',
        'serviceName': 'Haircut',
        'serviceCategory': 'Hair',
        'barberName': 'Vikram',
        'dateLabel': '28 Dec 2026',
        'timeSlot': '03:15 PM',
        'durationMinutes': '45',
        'address': '101 High St',
        'totalAmount': '600.00',
        'isPaid': '1',
        'paymentMethod': 'UPI',
      };

      expect(service.showReminderFromPushData(pushData), isTrue);
      expect(shown.length, 1);
      expect(shown.first.id, 'bk-100');
      expect(shown.first.bookingCode, 'NYO-100');
      expect(shown.first.isMerchant, isFalse);
      expect(shown.first.studioName, 'Studio Luxe');
      expect(shown.first.serviceName, 'Haircut');
      expect(shown.first.totalAmount, 600);
      expect(shown.first.isPaid, isTrue);

      // Duplicate push without force is suppressed.
      expect(service.showReminderFromPushData(pushData), isFalse);
      expect(shown.length, 1);

      // Explicit notification tap (force: true) re-opens the popup.
      expect(service.showReminderFromPushData(pushData, force: true), isTrue);
      expect(shown.length, 2);

      // Local timer update for the exact same booking & time is also deduplicated.
      service.updateCustomerBookings([
        CustomerBookingItem(
          id: 'bk-100',
          serviceId: 'NYO-100',
          dateTimeLabel: '28 Dec 2026 - 03:15 PM',
          studioId: 'st-1',
          studioName: 'Studio Luxe',
          address: '101 High St',
          imageAsset: '',
          serviceName: 'Haircut',
          serviceCategory: 'Hair',
          barberName: 'Vikram',
          dateLabel: '28 Dec 2026',
          timeSlot: '03:15 PM',
          totalAmount: 600,
          remindMe: true,
          status: CustomerBookingStatus.upcoming,
          isPaid: true,
          paymentMethod: 'UPI',
          scheduledAt: scheduledAt,
          totalMinutes: 45,
        ),
      ]);
      expect(shown.length, 2);

      service.onClose();
    });

    test('parses merchant push payload cleanly', () {
      final details = UpcomingAppointmentDetails.fromPushData({
        'event': 'booking_reminder_15m',
        'role': 'merchant',
        'bookingId': 'bk-200',
        'bookingCode': 'NYO-200',
        'scheduledAt': '2026-12-28T15:15:00+05:30',
        'customerName': 'Neha Patel',
        'serviceName': 'Facial',
        'barberName': 'Priya',
        'dateLabel': '28 Dec 2026',
        'timeSlot': '03:15 PM',
        'durationMinutes': '60',
        'chairLabel': 'Chair 3',
        'totalAmount': '1500.00',
        'isPrepaid': '0',
      });

      expect(details, isNotNull);
      expect(details!.isMerchant, isTrue);
      expect(details.customerName, 'Neha Patel');
      expect(details.chairLabel, 'Chair 3');
      expect(details.durationMinutes, 60);
      expect(details.totalAmount, 1500);
      expect(details.isPaid, isFalse);
    });
  });
}
