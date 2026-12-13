import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';

void main() {
  tearDown(Get.reset);

  Widget buildMerchantApp() {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.merchantShell,
        getPages: AppPages.routes,
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Merchant Bookings tab renders live chair, arriving next, and tabs',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Scan client QR to sync chair timer'), findsOneWidget);
    expect(find.text('Quick Scan'), findsOneWidget);

    expect(find.text('Upcoming (3)'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);

    expect(find.text('Chair 02 · Live'), findsOneWidget);
    expect(find.textContaining('/  45m'), findsOneWidget);
    expect(find.text('Aarav Mehta'), findsOneWidget);
    expect(find.text('#NYO-4829'), findsOneWidget);
    expect(find.text('Scan to End'), findsOneWidget);

    expect(find.text('Arriving Next'), findsOneWidget);
    expect(find.text('Rohan Kapoor'), findsOneWidget);
    expect(find.text('\$38'), findsOneWidget);
    expect(find.text('Daniel Brooks'), findsOneWidget);
    expect(find.text('\$28'), findsOneWidget);
  });

  testWidgets('QR scan check-in/out and History/Cancelled tabs work cleanly',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();

    // Scan to End Aarav Mehta's live session
    await tester.tap(find.text('Scan to End'));
    await tester.pumpAndSettle();
    expect(find.text('Scan QR to Complete Session'), findsOneWidget);

    await tester.tap(find.text('Confirm & End Timer'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming (2)'), findsOneWidget);

    // Switch to History tab
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Aarav Mehta'), findsOneWidget);
    expect(find.text('Vikram Sen'), findsOneWidget);
    expect(find.text('Edit'), findsNWidgets(2));

    // Switch to Cancelled tab
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Liam Parker'), findsOneWidget);
    expect(find.text('Rescheduled by consumer'), findsOneWidget);
  });
}
