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

  testWidgets('Merchant Insights tab renders KPIs, chart, and suggestions',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    expect(find.text('Studio Insights'), findsOneWidget);
    expect(find.text('Performance & local ranking'), findsOneWidget);
    expect(find.text('Top 5% SoHo'), findsOneWidget);

    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);

    expect(find.text('Weekly Revenue'), findsOneWidget);
    expect(find.text('\$3,420'), findsOneWidget);
    expect(find.text('+14% vs last week'), findsOneWidget);
    expect(find.text('Completed Cuts'), findsOneWidget);
    expect(find.text('76'), findsOneWidget);
    expect(find.text('98% on-time sync'), findsOneWidget);

    expect(find.text('Daily Bookings'), findsOneWidget);
    expect(find.text('Nov 29 – Dec 5'), findsOneWidget);

    expect(find.text('Suggestions for You'), findsOneWidget);
    expect(find.text('Unlock Top 3 Studio Ranking'), findsOneWidget);
    expect(find.text('Explore Partner Membership'), findsOneWidget);
    expect(find.text('Run Local Studio Ads'), findsOneWidget);
    expect(find.text('Reach 1,200+ nearby clients'), findsOneWidget);
  });

  testWidgets('Switching Daily and Monthly tabs updates Insights metrics',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Revenue'), findsOneWidget);
    expect(find.text('\$540'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Revenue'), findsOneWidget);
    expect(find.text('\$14,280'), findsOneWidget);
    expect(find.text('312'), findsOneWidget);
  });
}
