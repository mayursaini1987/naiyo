import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/services/booking_request_overlay_service.dart';
import 'package:naiyo/core/services/booking_request_popup_coordinator.dart';
import 'package:naiyo/core/widgets/booking_request_popup.dart';

class _FakeBookingRequestOverlayService extends BookingRequestOverlayService {
  _FakeBookingRequestOverlayService({required this.overlayGranted});

  bool overlayGranted;
  int requestCalls = 0;
  int dismissCalls = 0;

  @override
  Future<bool> canDrawOverlays() async => overlayGranted;

  @override
  Future<bool> requestOverlayPermission() async {
    requestCalls++;
    return overlayGranted;
  }

  @override
  Future<void> dismissOverlay() async {
    dismissCalls++;
  }

  @override
  Future<BookingRequestOverlayEvent?> consumePendingPayload() async => null;

  @override
  void attachChannelHandler() {}
}

Widget _wrapDialog(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(412, 920),
    builder: (context, _) => GetMaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  tearDown(Get.reset);

  group('BookingRequestNotificationPayload', () {
    test('parses snake_case notification data and round-trips JSON', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        {
          'booking_id': 'bk_42',
          'booking_code': '#NY-42',
          'customer_name': 'Aarav Mehta',
          'service_name': 'Haircut & Beard',
          'service_category': 'Grooming',
          'barber_name': 'Rohan',
          'date_label': 'Mon, 30 Dec',
          'time_slot': '11:30 AM',
          'total_amount': '₹550',
        },
        title: 'New Booking Request',
        body: 'Aarav Mehta requested Haircut & Beard',
      );

      expect(payload.bookingId, 'bk_42');
      expect(payload.bookingCode, '#NY-42');
      expect(payload.customerName, 'Aarav Mehta');
      expect(payload.serviceName, 'Haircut & Beard');
      expect(payload.serviceCategory, 'Grooming');
      expect(payload.displayStylist, 'Rohan');
      expect(payload.needsStylistAssignment, isFalse);
      expect(payload.displayTimeLabel, 'Mon, 30 Dec · 11:30 AM');
      expect(payload.formattedPrice, '₹550');

      final roundTripped = BookingRequestNotificationPayload.fromJsonString(
        payload.toJsonString(),
      );
      expect(roundTripped, isNotNull);
      expect(roundTripped!.bookingId, 'bk_42');
      expect(roundTripped.customerName, 'Aarav Mehta');
      expect(roundTripped.price, 550);
    });

    test('detects Any Stylist when barberName is empty or Any Stylist', () {
      final payload = BookingRequestNotificationPayload.fromDataMap({
        'bookingId': 'bk_7',
        'customerName': 'Priya Singh',
        'serviceName': 'Blow Dry',
        'barberName': 'Any Stylist',
      });

      expect(payload.needsStylistAssignment, isTrue);
      expect(payload.displayStylist, 'Any');
      expect(payload.dedupKey, 'bk_7');
    });

    test('parses customer, service, and date/time from notification body when structured keys are missing', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        const {},
        title: 'New Booking Request',
        body: 'Mayur Saini requested Beard Trimming on Tue, 30 Dec at 4:00 PM.',
      );

      expect(payload.customerName, 'Mayur Saini');
      expect(payload.serviceName, 'Beard Trimming');
      expect(payload.displayTimeLabel, 'Tue, 30 Dec at 4:00 PM');
      expect(payload.formattedPrice, '—');
    });

    test('separates total amount from date and time in notification body', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        const {},
        title: 'New Booking Request',
        body:
            'Mayur Saini requested Classic Haircut on Tue, Dec 29 7:30 PM · Total: ₹100 (Pay at salon)',
      );

      expect(payload.customerName, 'Mayur Saini');
      expect(payload.serviceName, 'Classic Haircut');
      expect(payload.displayTimeLabel, 'Tue, Dec 29 7:30 PM');
      expect(payload.price, 100);
      expect(payload.formattedPrice, '₹100');
    });

    test('replaces placeholder New Client with customer name parsed from body', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        const {
          'customerName': 'New Client',
          'serviceName': 'Booking request',
          'timeLabel': 'See details',
        },
        body:
            'Mayur Saini requested Classic Haircut on Tue, Dec 29 7:30 PM · Total: ₹100',
      );

      expect(payload.customerName, 'Mayur Saini');
      expect(payload.serviceName, 'Classic Haircut');
      expect(payload.displayTimeLabel, 'Tue, Dec 29 7:30 PM');
      expect(payload.formattedPrice, '₹100');
    });

    test('parses customer name from "New booking request from ..." body format', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        const {},
        body:
            'New booking request from Mayur Saini for Classic Haircut on Tue, Dec 29 7:30 PM · Total: ₹100',
      );

      expect(payload.customerName, 'Mayur Saini');
      expect(payload.serviceName, 'Classic Haircut');
      expect(payload.displayTimeLabel, 'Tue, Dec 29 7:30 PM');
      expect(payload.formattedPrice, '₹100');
    });

    test('prefers explicit data keys over parsed notification body', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        const {
          'customer_name': 'Aarav',
          'service_name': 'Haircut',
          'date_label': 'Wed, 31 Dec',
          'time_slot': '2:30 PM',
        },
        body: 'Mayur Saini requested Beard Trimming on Tue, 30 Dec at 4:00 PM',
      );

      expect(payload.customerName, 'Aarav');
      expect(payload.serviceName, 'Haircut');
      expect(payload.displayTimeLabel, 'Wed, 31 Dec · 2:30 PM');
    });

    test('reads alternate scheduledAt key for displayTimeLabel', () {
      final payload = BookingRequestNotificationPayload.fromDataMap(
        const {
          'customerName': 'Mayur Saini',
          'serviceName': 'Beard Trimming',
          'scheduledAt': 'Tue, 30 Dec · 4:00 PM',
        },
      );

      expect(payload.displayTimeLabel, 'Tue, 30 Dec · 4:00 PM');
    });
  });

  group('BookingRequestPopup widget', () {
    testWidgets('renders all booking details and fires action callbacks', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var accepted = false;
      var rejected = false;
      var proposed = false;
      var dismissed = false;
      var allowedOverlay = false;

      const payload = BookingRequestNotificationPayload(
        bookingId: 'bk_99',
        bookingCode: '#NY-99',
        customerName: 'Vikram Patel',
        serviceName: 'Skin Fade',
        serviceCategory: 'Hair',
        barberName: 'Any Stylist',
        dateLabel: 'Tue, 31 Dec',
        timeSlot: '04:00 PM',
        price: 499,
      );

      await tester.pumpWidget(
        _wrapDialog(
          BookingRequestPopup(
            payload: payload,
            showOverlayPermissionHint: true,
            onAccept: () => accepted = true,
            onReject: () => rejected = true,
            onProposeNewTime: () => proposed = true,
            onDismiss: () => dismissed = true,
            onEnableOverlayPermission: () => allowedOverlay = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('New booking request'), findsOneWidget);
      expect(find.text('#NY-99'), findsOneWidget);
      expect(find.text('Vikram Patel'), findsOneWidget);
      expect(find.text('Assign required'), findsOneWidget);
      expect(find.text('Skin Fade (Hair)'), findsOneWidget);
      expect(find.text('Tue, 31 Dec · 04:00 PM'), findsOneWidget);
      expect(find.text('₹499'), findsOneWidget);
      expect(find.text('Assign & Accept'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);
      expect(find.text('Propose New Time'), findsOneWidget);

      await tester.tap(find.text('Allow'));
      expect(allowedOverlay, isTrue);

      await tester.tap(find.text('Assign & Accept'));
      expect(accepted, isTrue);

      await tester.tap(find.text('Reject'));
      expect(rejected, isTrue);

      await tester.tap(find.text('Propose New Time'));
      expect(proposed, isTrue);

      await tester.tap(find.byTooltip('Close'));
      expect(dismissed, isTrue);
    });
  });

  group('BookingRequestPopupCoordinator', () {
    testWidgets(
      'auto-opens popup on foreground notification when overlay permission is granted',
      (tester) async {
        final fakeOverlay = _FakeBookingRequestOverlayService(
          overlayGranted: true,
        );
        final coordinator = Get.put(
          BookingRequestPopupCoordinator(overlayService: fakeOverlay),
        );

        await tester.pumpWidget(_wrapDialog(const SizedBox.shrink()));
        await tester.pump();

        const payload = BookingRequestNotificationPayload(
          bookingId: 'bk_101',
          bookingCode: '#NY-101',
          customerName: 'Neha Verma',
          serviceName: 'Hair Spa',
          barberName: 'Karan',
          dateLabel: 'Today',
          timeSlot: '05:00 PM',
          price: 899,
        );

        final shown = await coordinator.handleForegroundBookingRequest(payload);
        await tester.pumpAndSettle();

        expect(shown, isTrue);
        expect(find.text('Neha Verma'), findsOneWidget);
        expect(find.text('Accept'), findsOneWidget);
        // No permission hint when Display Over Other Apps is already granted.
        expect(find.text('Allow'), findsNothing);
      },
    );

    testWidgets(
      'skips auto-popup when overlay permission is denied, but opens popup on notification tray tap',
      (tester) async {
        final fakeOverlay = _FakeBookingRequestOverlayService(
          overlayGranted: false,
        );
        final coordinator = Get.put(
          BookingRequestPopupCoordinator(overlayService: fakeOverlay),
        );

        await tester.pumpWidget(_wrapDialog(const SizedBox.shrink()));
        await tester.pump();

        const payload = BookingRequestNotificationPayload(
          bookingId: 'bk_102',
          bookingCode: '#NY-102',
          customerName: 'Kabir Joshi',
          serviceName: 'Beard Trim',
          barberName: 'Sam',
          dateLabel: 'Today',
          timeSlot: '06:30 PM',
          price: 299,
        );

        final autoShown = await coordinator.handleForegroundBookingRequest(
          payload,
        );
        await tester.pumpAndSettle();

        expect(autoShown, isFalse);
        expect(find.text('Kabir Joshi'), findsNothing);

        final tapShown = await coordinator.openFromNotificationTap(payload);
        await tester.pumpAndSettle();

        expect(tapShown, isTrue);
        expect(find.text('Kabir Joshi'), findsOneWidget);
        expect(find.text('Beard Trim'), findsOneWidget);
        expect(find.text('Accept'), findsOneWidget);
        expect(find.text('Reject'), findsOneWidget);
        expect(find.text('Propose New Time'), findsOneWidget);
        // Offers non-blocking hint to enable Display Over Other Apps.
        expect(find.text('Allow'), findsOneWidget);
      },
    );
  });
}
