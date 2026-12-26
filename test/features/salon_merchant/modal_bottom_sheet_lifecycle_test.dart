import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_detail_view.dart';

void main() {
  tearDown(Get.reset);

  void setMobileViewport(WidgetTester tester, {double width = 412}) {
    tester.view.physicalSize = Size(width, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget buildApp({String? initialRoute, Widget? home}) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: home == null ? initialRoute : null,
        getPages: AppPages.routes,
        home: home,
      ),
    );
  }

  Future<void> submitSheetDuringKeyboardHide(
    WidgetTester tester,
    Finder submitButton,
  ) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pump();

    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);

    // Trigger viewport-inset change while the modal exit animation is still active.
    await tester.pump(const Duration(milliseconds: 50));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'MerchantStaffView editor sheet survives viewInsets changes during pop',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildApp(initialRoute: AppRoutes.merchantStaff));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Staff'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Vikram S.');
      await tester.enterText(find.byType(TextField).at(2), 'Skin Fade');

      await submitSheetDuringKeyboardHide(
        tester,
        find.text('Save Staff Member'),
      );

      expect(find.text('Vikram S.'), findsOneWidget);
    },
  );

  testWidgets(
    'MerchantServicesView editor sheet survives viewInsets changes during pop',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        buildApp(initialRoute: AppRoutes.merchantServices),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Service'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Royal Beard Trim');

      await submitSheetDuringKeyboardHide(tester, find.text('Save Service'));

      expect(find.text('Royal Beard Trim'), findsOneWidget);
    },
  );

  testWidgets(
    'MerchantBookingsView walk-in and edit sheets survive viewInsets changes during pop',
    (WidgetTester tester) async {
      // Use extra horizontal room so an unrelated UpcomingBookingCard overflow does not mask sheet checks.
      setMobileViewport(tester, width: 460);
      await tester.pumpWidget(buildApp(initialRoute: AppRoutes.merchantShell));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Booking'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add Walk-In'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(1), 'Kabir N.');
      await submitSheetDuringKeyboardHide(tester, find.text('Add to Upcoming'));

      expect(find.text('Kabir N.'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit').first);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Signature Fade');
      await submitSheetDuringKeyboardHide(tester, find.text('Save Changes'));

      expect(find.textContaining('Signature Fade'), findsOneWidget);
    },
  );

  testWidgets(
    'MerchantPayoutsView bank sheet survives viewInsets changes during pop',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        buildApp(initialRoute: AppRoutes.merchantPayouts),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'ICICI ••9012');
      await submitSheetDuringKeyboardHide(
        tester,
        find.text('Save Bank Account'),
      );

      expect(find.text('ICICI ••9012'), findsOneWidget);
    },
  );

  testWidgets(
    'SalonDetailView review sheet survives viewInsets changes during pop',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      const studio = SalonStudio(
        id: 'studio-review-test',
        name: 'Maison Noir Grooming',
        isVerified: true,
        rating: 4.9,
        distanceKm: 0.6,
        nextSlot: 'Today 4:30 PM',
        startingPrice: 38,
        categories: [StudioCategory.haircutAndFade],
      );
      await tester.pumpWidget(
        buildApp(home: const SalonDetailView(studio: studio)),
      );
      await tester.pumpAndSettle();

      final verticalScrollable = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      await tester.scrollUntilVisible(
        find.text('Write Review'),
        250,
        scrollable: verticalScrollable,
      );
      await tester.tap(find.text('Write Review'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'Sharp fade and great service.',
      );
      await submitSheetDuringKeyboardHide(tester, find.text('Submit Review'));

      expect(find.text('Sharp fade and great service.'), findsOneWidget);
    },
  );
}
