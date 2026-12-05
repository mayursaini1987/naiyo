import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/main.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('Splash renders NAIYO and navigates to Welcome screen', (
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

    expect(find.text('NAIYO'), findsOneWidget);
    expect(find.text('Salon & Barber'), findsOneWidget);
    expect(find.text('Your Chair, Timed\n& Transparent.'), findsOneWidget);
    expect(find.text('Location Access'), findsOneWidget);
    expect(find.text('Slot Reminders'), findsOneWidget);
    expect(find.text('Enabled'), findsNWidgets(2));
    expect(find.text('Continue with Mobile Number'), findsOneWidget);
    expect(find.text('Zero hidden fees · Verified studios only'), findsOneWidget);

    // Tapping Location Access toggles it and re-enables on second tap
    await tester.tap(find.text('Location Access'));
    await tester.pumpAndSettle();
    expect(find.text('Enable'), findsOneWidget);

    await tester.tap(find.text('Location Access'));
    await tester.pumpAndSettle();
    expect(find.text('Enabled'), findsNWidgets(2));

    // Continue with Mobile Number navigates to LoginView
    await tester.tap(find.text('Continue with Mobile Number'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Choose your account type'), findsOneWidget);
  });
}
