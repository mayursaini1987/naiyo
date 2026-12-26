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

  testWidgets(
    'Merchant Dashboard renders studio status, staff, controls, and nav',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildMerchantApp());
      await tester.pumpAndSettle();

      expect(find.text('Verified Studio'), findsOneWidget);
      expect(find.text('Maison Noir'), findsOneWidget);
      expect(find.text('P'), findsOneWidget);

      expect(find.text('Studio Online'), findsOneWidget);
      expect(find.text('Accepting Bookings'), findsOneWidget);
      expect(find.text('3 chairs active · Next slot 4:30 PM'), findsOneWidget);
      expect(
        find.byKey(const Key('dashboard_add_walk_in_button')),
        findsOneWidget,
      );
      expect(find.text('Add Walk-In'), findsOneWidget);

      expect(find.text('Staff Availability'), findsOneWidget);
      expect(find.text('3 of 3 on floor'), findsOneWidget);
      expect(find.text('Julien'), findsOneWidget);
      expect(find.text('Master Barber'), findsOneWidget);
      expect(find.text('Elena'), findsOneWidget);
      expect(find.text('Senior Stylist'), findsOneWidget);
      expect(find.text('Marcus'), findsOneWidget);
      expect(find.text('Beard Specialist'), findsOneWidget);
      expect(find.text('On Floor'), findsNWidgets(3));
      expect(find.text('Off Floor'), findsNothing);
      expect(
        find.byKey(const Key('staff_availability_toggle_staff_julien')),
        findsOneWidget,
      );
      expect(find.text('Add'), findsOneWidget);

      expect(find.text('Studio Controls'), findsOneWidget);
      expect(find.text('Edit Services'), findsOneWidget);
      expect(find.text('12 active items'), findsOneWidget);
      expect(find.text('Service Score'), findsOneWidget);
      expect(find.text('98%'), findsOneWidget);
      expect(find.text('4.9★ · 240 reviews'), findsOneWidget);
      expect(find.text('Add Staff'), findsOneWidget);
      expect(find.text('ID & selfie check'), findsOneWidget);
      expect(find.text('Verification'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('GST & bank clear'), findsOneWidget);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Booking'), findsOneWidget);
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
    },
  );

  testWidgets(
    'Toggling studio availability, staff status, and P avatar works',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildMerchantApp());
      await tester.pumpAndSettle();

      // Toggle Studio Online OFF
      await tester.tap(find.byKey(const Key('studio_availability_toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Studio Offline'), findsOneWidget);
      expect(find.text('Bookings Paused'), findsOneWidget);

      // Toggle back ON
      await tester.tap(find.byKey(const Key('studio_availability_toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Accepting Bookings'), findsOneWidget);

      // Toggle Julien off floor using the clearly visible switch
      await tester.tap(
        find.byKey(const Key('staff_availability_toggle_staff_julien')),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 of 3 on floor'), findsOneWidget);
      expect(find.text('2 chairs active · Next slot 4:30 PM'), findsOneWidget);
      expect(find.text('On Floor'), findsNWidgets(2));
      expect(find.text('Off Floor'), findsOneWidget);

      // Tapping the staff tile still toggles availability back on
      await tester.tap(find.text('Julien'));
      await tester.pumpAndSettle();
      expect(find.text('3 of 3 on floor'), findsOneWidget);
      expect(find.text('On Floor'), findsNWidgets(3));
      expect(find.text('Off Floor'), findsNothing);

      // Tap P avatar to jump to More tab
      await tester.tap(find.text('P').first);
      await tester.pumpAndSettle();
      expect(find.text('Pranav Sharma'), findsOneWidget);
      expect(find.text('Naiyo Wallet Balance'), findsOneWidget);

      // Clear any toast timers left by the availability confirmations.
      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Add Walk-In button on Merchant Dashboard opens walk-in booking sheet',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildMerchantApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dashboard_add_walk_in_button')));
      await tester.pumpAndSettle();

      expect(find.text('Add Walk-In Client'), findsOneWidget);
      expect(find.text('Add to Upcoming'), findsOneWidget);
    },
  );
}
