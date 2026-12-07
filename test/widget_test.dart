import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/main.dart';

void main() {
  tearDown(Get.reset);

  testWidgets(
      'Splash renders NAIYO and navigates to Landing screen when logged out', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const NaiyoApp());

    expect(find.text('N'), findsOneWidget);
    expect(find.text('AIYO'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ultimate Salon'), findsOneWidget);
    expect(
      find.text(
        'Discover a world of beauty at your fingertips with NAIYO, the ultimate salon booking app.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(ElevatedButton, "Let's Get Started"), findsOneWidget);
    expect(find.text('Already have an account? '), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // Tapping Sign In navigates to the Sign In screen
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text("Hi! Welcome back, you've been missed"), findsOneWidget);
  });
}
