import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp(String initialRoute) {
    return GetMaterialApp(
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Booking screen renders services, slots, barbers, and upfront total',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Transparent Service & Slot'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);

    expect(find.text('1. Choose Service'), findsOneWidget);
    expect(find.text('Atelier Cut & Beard'), findsWidgets);
    expect(find.text('45 min · Selected'), findsOneWidget);
    expect(find.text('Signature Skin Fade'), findsOneWidget);
    expect(find.text('35 min · Taper & wash'), findsOneWidget);

    expect(find.text('2. Select Date & Time'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Dec 5'), findsOneWidget);
    expect(find.text('4:30 PM'), findsOneWidget);
    expect(find.text('5:15 PM'), findsOneWidget);
    expect(find.text('6:00 PM'), findsOneWidget);

    expect(find.text('3. Choose Barber'), findsOneWidget);
    expect(find.text('Julien M.'), findsOneWidget);
    expect(find.text('Elena V.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Total Upfront'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('Total Upfront'), findsOneWidget);
    expect(find.text('\$48.00'), findsWidgets);
    expect(find.text('Pay \$48.00 & Get QR Ticket'), findsOneWidget);
  });

  testWidgets(
      'Selecting service, slot, and barber updates price, shows Payment Successful, and opens QR ticket',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Signature Skin Fade'));
    await tester.pumpAndSettle();

    expect(find.text('35 min · Selected'), findsOneWidget);
    expect(find.text('Pay \$38.00 & Get QR Ticket'), findsOneWidget);

    await tester.ensureVisible(find.text('5:15 PM'));
    await tester.tap(find.text('5:15 PM'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Elena V.'),
      150,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.ensureVisible(find.text('Elena V.'));
    await tester.tap(find.text('Elena V.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pay \$38.00 & Get QR Ticket'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Successful!'), findsOneWidget);
    expect(find.text('Your Booking has been successfully done'), findsOneWidget);
    expect(find.text('View E-Receipt'), findsOneWidget);
    expect(find.text('Back to home'), findsOneWidget);

    await tester.tap(find.text('View E-Receipt'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.textContaining('Booking ID: NY-'), findsOneWidget);
    expect(find.text('Signature Skin Fade'), findsOneWidget);
    expect(find.text('Elena V.'), findsOneWidget);
    expect(find.text('\$38.00'), findsOneWidget);
  });

  testWidgets('PaymentSuccessView animates in and navigates Back to home',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerPaymentSuccess));

    // Mid-animation frame before settling
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Payment Successful!'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Your Booking has been successfully done'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);
  });

  testWidgets('Book Now from Customer Home navigates to CustomerBookingView',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(verticalScroll, const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    expect(find.text('Transparent Service & Slot'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
  });

  testWidgets(
      'Customer Bookings tab renders Upcoming, Completed, Cancelled, Remind me, Cancel, and View E-Receipt',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Booking'));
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

    // Toggle Remind me switch
    final firstSwitch = find.bySemanticsLabel('Remind me').first;
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();

    // Cancel first booking via confirmation bottom sheet
    await tester.tap(find.text('Cancel').first);
    await tester.pumpAndSettle();
    expect(find.text('Cancel Booking?'), findsOneWidget);
    await tester.tap(find.text('Yes, Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsNothing);

    // Switch to Completed tab
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Re-Book'), findsWidgets);

    // Switch to Cancelled tab and verify newly cancelled booking appears
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsOneWidget);

    // Search filters bookings
    await tester.tap(find.bySemanticsLabel('Search bookings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Atelier');
    await tester.pumpAndSettle();
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsNothing);
  });
}
