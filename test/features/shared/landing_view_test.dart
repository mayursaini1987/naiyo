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
      initialRoute: AppRoutes.landing,
      getPages: AppPages.routes,
    );
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('LandingView renders mockup, headline, and navigates to Sign Up', (
    WidgetTester tester,
  ) async {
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

    expect(find.text('Create Account'), findsOneWidget);
  });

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
}
