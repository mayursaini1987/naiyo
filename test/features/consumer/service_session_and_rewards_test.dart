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

  Widget buildApp(String initialRoute) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: initialRoute,
        getPages: AppPages.routes,
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Chair Sync Pass renders live timer, QR, and submits feedback',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerServiceSession));
    await tester.pumpAndSettle();

    expect(find.text('Chair Sync Pass'), findsOneWidget);
    expect(find.text('#NYO-4829'), findsOneWidget);
    expect(find.text('In Chair'), findsOneWidget);
    expect(find.text('18 : 42'), findsOneWidget);
    expect(find.text('Atelier Cut & Beard · Chair 02'), findsOneWidget);
    expect(find.text('Julien Moreau'), findsOneWidget);
    expect(find.text('Paid \$48'), findsOneWidget);
    expect(find.text('Session End & Check-In QR'), findsOneWidget);
    expect(find.text('BOOKING ID: NYO-4829'), findsOneWidget);

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(verticalScroll, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Review & Earn +25 Coins'));
    await tester.pumpAndSettle();

    expect(find.text('Review Submitted · +25 Coins Earned'), findsOneWidget);
  });

  testWidgets('Reward tab renders wallet coins, spin wheel, and referral card',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reward'));
    await tester.pumpAndSettle();

    expect(find.text('Naiyo Rewards'), findsOneWidget);
    expect(find.text('240 Coins'), findsOneWidget);
    expect(find.text('1 Free Spin Available'), findsOneWidget);
    expect(find.text('Spin & Win Grooming Perks'), findsOneWidget);
    expect(find.text('Spin the Wheel'), findsOneWidget);

    await tester.tap(find.text('Spin the Wheel'));
    await tester.pumpAndSettle();

    expect(find.text('290 Coins'), findsOneWidget);
    expect(find.text('Spin Claimed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Chair Sync Pass'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('Refer & Earn 100 Coins'), findsOneWidget);
    expect(find.text('NAIYO-AARAV'), findsOneWidget);
    expect(find.text('Friends & Family Booking'), findsOneWidget);

    await tester.tap(find.text('Chair Sync Pass'));
    await tester.pumpAndSettle();

    expect(find.text('Session End & Check-In QR'), findsOneWidget);
  });
}
