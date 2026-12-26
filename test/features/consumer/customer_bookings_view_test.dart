import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/consumer/booking/presentation/bindings/customer_booking_binding.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/booking_qr_ticket_view.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/customer_bookings_view.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp() {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: CustomerBookingBinding(),
        initialRoute: '/bookings-test',
        getPages: [
          GetPage(
            name: '/bookings-test',
            page: () => const CustomerBookingsView(),
            binding: CustomerBookingBinding(),
          ),
          GetPage(
            name: AppRoutes.customerBookingTicket,
            page: BookingQrTicketView.new,
            binding: CustomerBookingBinding(),
          ),
          GetPage(
            name: AppRoutes.customerBooking,
            page: () => const Scaffold(body: Center(child: Text('New Booking'))),
          ),
        ],
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets(
      'CustomerBookingsView renders Upcoming cards, Remind me switch, Cancel, and View E-Receipt',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final semantics = tester.ensureSemantics();
    Get.put<CustomerBookingRepository>(CustomerBookingRepositoryImpl());
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);

    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsOneWidget);
    expect(find.text('Aug 28, 2024 - 10:00 AM'), findsOneWidget);
    expect(find.text('Glamour Haven'), findsNWidgets(2));
    expect(find.text('G8502 Preston Rd. Inglewood'), findsNWidgets(2));
    expect(find.text('Remind me'), findsNWidgets(2));
    expect(find.text('Cancel'), findsNWidgets(2));
    expect(find.text('View E-Receipt'), findsNWidgets(2));
    expect(find.textContaining('#HR452SA54'), findsNWidgets(2));

    // Toggle Remind me switch
    final firstSwitch = find.bySemanticsLabel('Remind me').first;
    expect(
      tester.getSemantics(firstSwitch).flagsCollection.isToggled,
      Tristate.isTrue,
    );
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(firstSwitch).flagsCollection.isToggled,
      Tristate.isFalse,
    );
    semantics.dispose();

    // Open E-Receipt
    await tester.tap(find.text('View E-Receipt').first);
    await tester.pumpAndSettle();
    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('Booking ID: HR452SA54'), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);
    expect(find.text('G8502 Preston Rd. Inglewood'), findsOneWidget);

    await tester.tap(find.text('Directions'));
    await tester.pumpAndSettle();
    expect(find.text('Studio Location'), findsOneWidget);
    expect(find.text('Copy Address'), findsOneWidget);
  });

  testWidgets(
      'CustomerBookingsView cancels upcoming booking, switches tabs, and searches',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    Get.put<CustomerBookingRepository>(CustomerBookingRepositoryImpl());
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Cancel first upcoming booking
    await tester.tap(find.text('Cancel').first);
    await tester.pumpAndSettle();
    expect(find.text('Cancel Booking?'), findsOneWidget);
    await tester.tap(find.text('Yes, Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsNothing);
    expect(find.text('Aug 28, 2024 - 10:00 AM'), findsOneWidget);

    // Switch to Completed tab
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Kronos Beard & Blade'), findsOneWidget);
    expect(find.text('Re-Book'), findsNWidgets(2));

    // Switch to Cancelled tab and verify cancelled booking moved here
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsOneWidget);
    expect(find.text('Atelier Lumière'), findsOneWidget);

    // Filter using search
    await tester.tap(find.bySemanticsLabel('Search bookings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lumière');
    await tester.pumpAndSettle();
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsNothing);
  });
}
