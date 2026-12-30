import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/customer_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/booking_request_card.dart';

void main() {
  const manyServices = [
    'Atelier Cut & Beard',
    'Signature Skin Fade',
    'Beard Sculpt & Steam',
    'Hot Towel Shave',
    'Botanical Scalp Detox',
    'Classic Scissor Cut',
  ];
  final manyServicesCsv = manyServices.join(', ');

  Widget wrap(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('CustomerBookingCard keeps single service plain without numbering',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final booking = const CustomerBookingItem(
      id: 'bk_single',
      serviceId: '#NYO-1001',
      dateTimeLabel: 'Dec 27, 2026 - 10:00 AM',
      studioId: 'studio_1',
      studioName: 'Maison Noir',
      address: '142 Mercer St',
      imageAsset: '',
      serviceName: 'Classic Scissor Cut',
      barberName: 'Julien M.',
      dateLabel: 'Dec 27, 2026',
      timeSlot: '10:00 AM',
      totalAmount: 42,
      remindMe: false,
      status: CustomerBookingStatus.pending,
    );

    await tester.pumpWidget(
      wrap(
        CustomerBookingCard(
          booking: booking,
          onToggleRemindMe: (_) {},
          onCancel: () {},
          onViewReceipt: () {},
          onRebook: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service'), findsOneWidget);
    expect(find.text('Classic Scissor Cut'), findsOneWidget);
    expect(find.text('1.'), findsNothing);
    expect(find.text('View all'), findsNothing);
  });

  testWidgets(
      'CustomerBookingCard shows all multiple services in a numbered column',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final booking = CustomerBookingItem(
      id: 'bk_multi',
      serviceId: '#NYO-2002',
      dateTimeLabel: 'Dec 27, 2026 - 11:00 AM',
      studioId: 'studio_1',
      studioName: 'Maison Noir',
      address: '142 Mercer St',
      imageAsset: '',
      serviceName: manyServicesCsv,
      barberName: 'Julien M.',
      dateLabel: 'Dec 27, 2026',
      timeSlot: '11:00 AM',
      totalAmount: 225,
      remindMe: false,
      status: CustomerBookingStatus.pending,
    );

    await tester.pumpWidget(
      wrap(
        CustomerBookingCard(
          booking: booking,
          onToggleRemindMe: (_) {},
          onCancel: () {},
          onViewReceipt: () {},
          onRebook: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Services (6)'), findsOneWidget);
    expect(find.text('View all'), findsNothing);

    double? previousY;
    for (var i = 0; i < manyServices.length; i++) {
      expect(find.text('${i + 1}.'), findsOneWidget);
      final serviceFinder = find.text(manyServices[i]);
      expect(serviceFinder, findsOneWidget);
      final currentY = tester.getTopLeft(serviceFinder).dy;
      if (previousY != null) {
        expect(currentY, greaterThan(previousY));
      }
      previousY = currentY;
    }
  });

  testWidgets(
      'BookingRequestCard shows all multiple services in a numbered column',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final booking = MerchantBooking(
      id: 'bk_req_multi',
      bookingCode: '#NYO-3003',
      customerName: 'Aarav Mehta',
      serviceName: manyServicesCsv,
      barberName: 'Elena V.',
      timeLabel: 'Tomorrow · 2:00 PM',
      price: 225,
      status: MerchantBookingStatus.pending,
    );

    await tester.pumpWidget(
      wrap(
        BookingRequestCard(
          booking: booking,
          onAccept: () {},
          onReject: () {},
          onProposeNewTime: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Services (6)'), findsOneWidget);
    expect(find.text('View all'), findsNothing);

    double? previousY;
    for (var i = 0; i < manyServices.length; i++) {
      expect(find.text('${i + 1}.'), findsOneWidget);
      final serviceFinder = find.text(manyServices[i]);
      expect(serviceFinder, findsOneWidget);
      final currentY = tester.getTopLeft(serviceFinder).dy;
      if (previousY != null) {
        expect(currentY, greaterThan(previousY));
      }
      previousY = currentY;
    }
  });
}
