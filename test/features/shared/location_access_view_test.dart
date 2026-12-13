import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/location_access_illustration.dart';

class _DeniedLocationPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    return AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    return AppPermissionStatus.granted;
  }
}

void main() {
  tearDown(Get.reset);

  Widget buildApp({PermissionService? permissionService}) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.locationAccess,
        getPages: AppPages.routes,
        onInit: () {
          if (permissionService != null) {
            Get.replace<PermissionService>(permissionService);
          }
        },
      ),
    );
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets(
      'LocationAccessView renders illustration, copy, and primary/secondary actions',
      (WidgetTester tester) async {
    setViewport(tester, const Size(412, 920));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(LocationAccessIllustration), findsOneWidget);
    expect(find.text('What is Your Location?'), findsOneWidget);
    expect(
      find.text(
        'We need to know your location in order to suggest\nnearby services.',
      ),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ElevatedButton, 'Allow Location Access'),
      findsOneWidget,
    );
    expect(find.text('Enter Location Manually'), findsOneWidget);

    final titleWidget = tester.widget<Text>(find.text('What is Your Location?'));
    expect(titleWidget.style?.fontSize, AppFontSizes.heading);
  });

  testWidgets('Allow Location Access navigates to Consumer Home when granted',
      (WidgetTester tester) async {
    setViewport(tester, const Size(412, 920));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Allow Location Access'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
  });

  testWidgets('Denied location permission displays prompt to enter manually',
      (WidgetTester tester) async {
    setViewport(tester, const Size(412, 920));
    await tester.pumpWidget(
      buildApp(permissionService: _DeniedLocationPermissionService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Allow Location Access'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location permission denied. Please enter your location manually.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'Enter Location Manually validates input, supports quick chips, and fits small viewport',
      (WidgetTester tester) async {
    setViewport(tester, const Size(360, 640));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Enter Location Manually'));
    await tester.pumpAndSettle();

    expect(find.text('Enter Your Location'), findsOneWidget);

    // Empty submission shows validation error
    await tester.tap(find.widgetWithText(ElevatedButton, 'Confirm Location'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your city or neighborhood'), findsOneWidget);

    // Select a suggested area chip and confirm
    await tester.tap(find.text('Williamsburg, Brooklyn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Confirm Location'));
    await tester.pumpAndSettle();

    expect(find.text('What is Your Location?'), findsNothing);
    expect(find.text('Current Location'), findsOneWidget);
    expect(find.text('Williamsburg, Brooklyn'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Nearby Studios'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('Nearby Studios'), findsOneWidget);
  });
}
