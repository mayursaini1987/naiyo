import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp() {
    return GetMaterialApp(
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.welcome,
      getPages: AppPages.routes,
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Customer end-to-end flow navigates regardless of empty inputs',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Welcome -> Login (empty inputs)
    await tester.tap(find.text('Continue with Mobile Number'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify & Continue'));
    await tester.pumpAndSettle();

    // Permissions -> User Details -> Customer Shell
    expect(find.text('Permissions'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Your Details'), findsOneWidget);
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);

    // Check Customer Booking & Profile tabs
    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Your Bookings'), findsOneWidget);

    await tester.tap(find.text('Active Chair Sync Pass'));
    await tester.pumpAndSettle();
    expect(find.text('Chair Sync Pass'), findsOneWidget);
  });

  testWidgets('Salon Owner end-to-end flow navigates regardless of empty inputs',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Welcome -> Salon & Barber Login -> Permissions -> Studio Verification
    await tester.tap(find.text('Salon & Barber'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify & Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Studio Verification'), findsOneWidget);

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(verticalScroll, const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Go to Studio Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Maison Noir'), findsOneWidget);

    // Switch through Owner tabs and jump to Customer flow
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Pranav Sharma'), findsOneWidget);

    await tester.drag(
      find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Switch to Customer Flow'));
    await tester.pumpAndSettle();
    expect(find.text('Nearby Studios'), findsOneWidget);
  });
}
