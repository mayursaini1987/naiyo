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

  Widget buildApp(String initialRoute) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: initialRoute,
        getPages: AppPages.routes,
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Studio Verification renders 4-stage tracker and services card',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantRegistration));
    await tester.pumpAndSettle();

    expect(find.text('Studio Verification'), findsOneWidget);
    expect(find.text('Completed within 24 hours'), findsOneWidget);

    expect(find.text('In Review · Step 3 of 4'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Estimated completion: 6h remaining'), findsOneWidget);

    expect(find.text('Verification Tracker'), findsOneWidget);
    expect(find.text('1. Registration'), findsOneWidget);
    expect(find.text('2. Document Verification'), findsOneWidget);
    expect(find.text('3. Staff & Shop Check'), findsOneWidget);
    expect(find.text('4. Verified Studio'), findsOneWidget);

    expect(find.text('Done'), findsNWidgets(2));
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    expect(find.text('Selected Services (12)'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('Editing selected services updates count and dashboard navigates',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantShell));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verification'));
    await tester.pumpAndSettle();
    expect(find.text('Studio Verification'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Select Studio Services'), findsOneWidget);

    await tester.ensureVisible(find.text('Kids Haircut'));
    await tester.tap(find.text('Kids Haircut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save (11)'));
    await tester.pumpAndSettle();

    expect(find.text('Selected Services (11)'), findsOneWidget);
  });
}
