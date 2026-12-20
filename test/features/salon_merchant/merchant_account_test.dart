import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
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

  testWidgets('Merchant More tab renders profile, wallet balance, and menu items',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.text('Pranav Sharma'), findsOneWidget);
    expect(find.text('+1 (212) 555-0194'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);

    expect(find.text('Naiyo Wallet Balance'), findsOneWidget);
    expect(find.text('480 Coins'), findsOneWidget);
    expect(find.text('\$1,240.00'), findsOneWidget);
    expect(find.text('Instant payout to HDFC ••4821'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);

    expect(find.text('Studio & KYC Details'), findsOneWidget);
    expect(find.text('View & edit registration & KYC'), findsOneWidget);
    expect(find.text('Partner Membership'), findsOneWidget);
    expect(find.text('Boost ranking & studio ads'), findsOneWidget);
    expect(find.text('Refer & Earn'), findsOneWidget);
    expect(find.text('Invite fellow salon merchants'), findsOneWidget);
    expect(find.text('Add Shop'), findsOneWidget);
    expect(find.text('Register another branch'), findsOneWidget);
    expect(find.text('Help & Policies'), findsOneWidget);
    expect(find.text('Payouts, cancellations & GST'), findsOneWidget);
  });

  testWidgets('Edit profile and Withdraw actions update Merchant Account state',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Aarav Sharma');
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Aarav Sharma'), findsOneWidget);

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('\$0.00'), findsOneWidget);
    expect(find.text('Settled'), findsOneWidget);
  });

  testWidgets('Settings allows viewing and editing Studio & KYC Details even after completion',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final storage = InMemoryStorageService();
    await storage.writeBool(AppConstants.keyOnboardingComplete, true);
    Get.put<StorageService>(storage);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Studio & KYC Details'));
    await tester.pumpAndSettle();

    expect(find.text('Launch Your Studio'), findsOneWidget);
    await tester.tap(find.text('Business Name & Hours'));
    await tester.pumpAndSettle();
    expect(find.text('Studio & KYC Setup'), findsOneWidget);
    expect(find.text('Salon Business Profile'), findsOneWidget);
  });
}
