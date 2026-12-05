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
      'Selecting service, slot, and barber updates price and opens QR ticket',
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
    await tester.ensureVisible(find.text('Elena V.'));
    await tester.tap(find.text('Elena V.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pay \$38.00 & Get QR Ticket'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.textContaining('Booking ID: NY-'), findsOneWidget);
    expect(find.text('Signature Skin Fade'), findsOneWidget);
    expect(find.text('Elena V.'), findsOneWidget);
    expect(find.text('\$38.00'), findsOneWidget);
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
}
