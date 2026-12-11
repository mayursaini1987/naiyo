import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/theme/app_theme.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp() {
    return GetMaterialApp(
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.landing,
      getPages: AppPages.routes,
    );
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'LandingView renders mockup, headline, and navigates through Onboarding to Sign Up',
    (WidgetTester tester) async {
      setViewport(tester, const Size(412, 920));
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('#SpecialForYou'), findsOneWidget);
      expect(find.text('Services'), findsOneWidget);
      expect(find.text('Top Rated Salons'), findsOneWidget);
      expect(find.text('Limited time!'), findsOneWidget);
      expect(find.text('Get Special Discount'), findsOneWidget);
      expect(find.textContaining('Ultimate Salon'), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, "Let's Get Started"),
        findsOneWidget,
      );
      expect(find.text('Sign In'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, "Let's Get Started"));
      await tester.pumpAndSettle();

      expect(find.text('Discover Nearby Beauty\nHavens'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Create Account'), findsOneWidget);
    },
  );

  testWidgets('LandingView Sign In link navigates to LoginView and fits small viewport', (
    WidgetTester tester,
  ) async {
    setViewport(tester, const Size(360, 640));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text('Continue as'), findsOneWidget);
  });

  testWidgets('Landing, Login, and Sign Up screens align with AppFontSizes', (
    WidgetTester tester,
  ) async {
    setViewport(tester, const Size(412, 920));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final landingHeadline = tester.widget<Text>(
      find.textContaining('Ultimate Salon'),
    );
    expect(landingHeadline.textSpan?.style?.fontSize, AppFontSizes.pageTitle);

    final landingSubtitle = tester.widget<Text>(
      find.text(
        'Discover a world of beauty at your fingertips with NAIYO, the ultimate salon booking app.',
      ),
    );
    expect(landingSubtitle.style?.fontSize, AppFontSizes.body);

    // Navigate through Onboarding to Sign Up and verify aligned header, subtitle, and input text size
    await tester.tap(find.widgetWithText(ElevatedButton, "Let's Get Started"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    final signUpTitle = tester.widget<Text>(find.text('Create Account'));
    expect(signUpTitle.style?.fontSize, AppFontSizes.pageTitle);

    final signUpSubtitle = tester.widget<Text>(
      find.text('Fill your information below or register\nwith your social account.'),
    );
    expect(signUpSubtitle.style?.fontSize, AppFontSizes.body);

    final signUpInput = tester.widget<EditableText>(
      find.byType(EditableText).first,
    );
    expect(signUpInput.style.fontSize, AppFontSizes.body);

    // Navigate to Sign In and verify aligned header, subtitle, and input text size
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    final loginTitle = tester.widget<Text>(
      find.text('Sign In').first,
    );
    expect(loginTitle.style?.fontSize, AppFontSizes.pageTitle);

    final loginSubtitle = tester.widget<Text>(
      find.text("Hi! Welcome back, you've been missed"),
    );
    expect(loginSubtitle.style?.fontSize, AppFontSizes.body);

    final loginInput = tester.widget<EditableText>(
      find.byType(EditableText).first,
    );
    expect(loginInput.style.fontSize, AppFontSizes.body);

    expect(AppTheme.light.textTheme.bodyLarge?.fontSize, AppFontSizes.body);
    expect(AppTheme.light.appBarTheme.titleTextStyle?.fontSize, AppFontSizes.title);
    expect(AppFontSizes.micro, 12.0);
    expect(AppFontSizes.subtitle, 12.0);
    expect(AppFontSizes.label, 14.0);
    expect(AppFontSizes.bodyLarge, 16.0);
    expect(AppFontSizes.titleSmall, 16.0);
  });
}
