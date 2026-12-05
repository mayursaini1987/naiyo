import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';

void main() {
  tearDown(Get.reset);

  Widget buildCustomerHomeApp() {
    return GetMaterialApp(
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.customerShell,
      getPages: AppPages.routes,
    );
  }

  testWidgets('Customer Home renders top bar, offer card, studios, and nav bar',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    expect(find.text('Current Location'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(find.text('All Studios'), findsOneWidget);
    expect(find.text('Haircut & Fade'), findsOneWidget);
    expect(find.text('Beard Ritual'), findsOneWidget);

    expect(find.text('First Visit Privilege'), findsOneWidget);
    expect(find.text('Complimentary\nHot Towel Ritual'), findsOneWidget);
    expect(find.text('NAIYO15'), findsOneWidget);

    expect(find.text('Nearby Studios'), findsOneWidget);
    expect(find.text('12 open now'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('\$38'), findsOneWidget);
    expect(find.text('Book Now'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Atelier Lumière'),
      250,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('\$45'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Reward'), findsOneWidget);
    expect(find.text('Booking'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Category chip and search filter nearby studios',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    // Tap Beard Ritual -> Atelier Lumiere does not offer Beard Ritual
    await tester.tap(find.text('Beard Ritual'));
    await tester.pumpAndSettle();

    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Atelier Lumière'), findsNothing);

    // Reset to All Studios and search for Atelier
    await tester.tap(find.text('All Studios'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Atelier');
    await tester.pumpAndSettle();

    expect(find.text('Atelier Lumière'), findsWidgets);
    expect(find.text('Maison Noir Grooming'), findsNothing);
  });
}
