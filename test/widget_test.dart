import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/main.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('Splash renders NAIYO and navigates to Login screen', (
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

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Choose your account type'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Salon Owner'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });
}
