import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/widgets/onboarding_booking_illustration.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/widgets/onboarding_chat_illustration.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/widgets/onboarding_stylists_illustration.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp() {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.onboarding,
        getPages: AppPages.routes,
      ),
    );
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('OnboardingView renders Slide 1 matching design and typography', (
    WidgetTester tester,
  ) async {
    setViewport(tester, const Size(412, 920));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.byType(OnboardingStylistsIllustration), findsOneWidget);
    expect(find.text('Discover Nearby Beauty\nHavens'), findsOneWidget);
    expect(
      find.text('Unlock the beauty secrets hidden in your neighborhood!'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Next'), findsOneWidget);
    expect(find.bySemanticsLabel('Previous'), findsNothing);

    final titleWidget = tester.widget<Text>(
      find.text('Discover Nearby Beauty\nHavens'),
    );
    expect(titleWidget.style?.fontSize, AppFontSizes.heading);

    final subtitleWidget = tester.widget<Text>(
      find.text('Unlock the beauty secrets hidden in your neighborhood!'),
    );
    expect(subtitleWidget.style?.fontSize, AppFontSizes.body);
  });

  testWidgets(
    'OnboardingView navigates through all 3 slides via Next/Previous and completes to Sign Up',
    (WidgetTester tester) async {
      setViewport(tester, const Size(412, 920));
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Advance from Slide 1 to Slide 2
      await tester.tap(find.bySemanticsLabel('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Effortless Appointments\nBookings'), findsOneWidget);
      expect(
        find.text(
          'Pick your dream salon, choose your preferred date, and secure your spot in a few taps.',
        ),
        findsOneWidget,
      );
      expect(find.byType(OnboardingBookingIllustration), findsOneWidget);
      expect(find.bySemanticsLabel('Previous'), findsOneWidget);
      expect(find.bySemanticsLabel('Next'), findsOneWidget);

      // Go back to Slide 1 and advance again
      await tester.tap(find.bySemanticsLabel('Previous'));
      await tester.pumpAndSettle();
      expect(find.text('Discover Nearby Beauty\nHavens'), findsOneWidget);
      expect(find.bySemanticsLabel('Previous'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Next'));
      await tester.pumpAndSettle();

      // Advance from Slide 2 to Slide 3
      await tester.tap(find.bySemanticsLabel('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Connect and Converse with\nSalons'), findsOneWidget);
      expect(
        find.text('Real-time chats for effortless beauty consultations.'),
        findsOneWidget,
      );
      expect(find.byType(OnboardingChatIllustration), findsOneWidget);
      expect(find.bySemanticsLabel('Previous'), findsOneWidget);
      expect(find.bySemanticsLabel('Get Started'), findsOneWidget);

      final skipOpacity = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.text('Skip'),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(skipOpacity.opacity, 0.0);

      // Finish onboarding -> Sign Up
      await tester.tap(find.bySemanticsLabel('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Create Account'), findsOneWidget);
    },
  );

  testWidgets('OnboardingView supports horizontal swiping and Skip on small viewport', (
    WidgetTester tester,
  ) async {
    setViewport(tester, const Size(360, 640));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(PageView), const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('Effortless Appointments\nBookings'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(PageView), const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('Connect and Converse with\nSalons'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(PageView), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.text('Effortless Appointments\nBookings'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
  });
}
