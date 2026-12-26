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

  testWidgets('Merchant Insights tab renders clear summary, KPIs, chart, and growth cards',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    expect(find.text('How your shop is doing'), findsOneWidget);
    expect(find.text('Top 5% in SoHo'), findsOneWidget);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('This Month'), findsOneWidget);

    expect(
      find.text(
        'This week, you earned ₹3,420 from 76 bookings (+14% vs last week).',
      ),
      findsOneWidget,
    );

    expect(find.text('Earnings'), findsOneWidget);
    expect(find.text('₹3,420'), findsOneWidget);
    expect(find.text('+14% vs last week'), findsOneWidget);
    expect(find.text('Bookings Done'), findsOneWidget);
    expect(find.text('76'), findsOneWidget);
    expect(find.text('98% started on time'), findsOneWidget);

    expect(find.text('Bookings by Day'), findsOneWidget);
    expect(find.text('Nov 29 – Dec 5'), findsOneWidget);
    expect(find.text('Sat: 17 bookings · Busiest'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Busiest'), findsOneWidget);
    expect(find.text('Latest'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Get More Bookings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Get More Bookings'), findsOneWidget);
    expect(find.text('Show Up Higher in Search'), findsOneWidget);
    expect(find.text('See Membership Plans'), findsOneWidget);
    expect(find.text('Promote Your Shop Nearby'), findsOneWidget);
  });

  testWidgets('Tapping a chart bar and ranking badge reveals helpful details',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thu'));
    await tester.pumpAndSettle();
    expect(find.text('Thu: 12 bookings'), findsOneWidget);

    await tester.tap(find.text('Top 5% in SoHo'));
    await tester.pumpAndSettle();
    expect(find.text('Got it'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
  });

  testWidgets('Switching Today and This Month tabs updates Insights metrics',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(
      find.text('Today, you earned ₹540 from 12 bookings (+9% vs yesterday).'),
      findsOneWidget,
    );
    expect(find.text('₹540'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    await tester.tap(find.text('This Month'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This month, you earned ₹14,280 from 312 bookings (+18% vs last month).',
      ),
      findsOneWidget,
    );
    expect(find.text('₹14,280'), findsOneWidget);
    expect(find.text('312'), findsOneWidget);
  });
}
