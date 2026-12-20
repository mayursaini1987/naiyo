import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp({
    EdgeInsets padding = EdgeInsets.zero,
    EdgeInsets viewInsets = EdgeInsets.zero,
  }) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.signUp,
        getPages: AppPages.routes,
        builder: (context, child) {
          final data = MediaQuery.of(context);
          return MediaQuery(
            data: data.copyWith(
              padding: padding,
              viewPadding: padding,
              viewInsets: viewInsets,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Finder pageScrollableFinder() => find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );

  void expectFitsInSingleView(WidgetTester tester, Size viewportSize) {
    expect(tester.takeException(), isNull);

    final scrollableState = tester.state<ScrollableState>(
      pageScrollableFinder(),
    );
    expect(
      scrollableState.position.maxScrollExtent,
      0.0,
      reason:
          'SignUpView should fit in a single view without scrolling on $viewportSize',
    );

    final headerRect = tester.getRect(find.text('Create Account'));
    final customerRect = tester.getRect(find.text('Customer'));
    final partnerRect = tester.getRect(find.text('Salon Partner'));
    final signUpButtonRect = tester.getRect(
      find.widgetWithText(ElevatedButton, 'Sign Up'),
    );
    final signInFooterRect = tester.getRect(find.text('Sign In'));

    expect(headerRect.top, greaterThanOrEqualTo(0));
    expect(customerRect.top, greaterThanOrEqualTo(0));
    expect(partnerRect.top, greaterThanOrEqualTo(0));
    expect(signUpButtonRect.bottom, lessThanOrEqualTo(viewportSize.height));
    expect(signInFooterRect.bottom, lessThanOrEqualTo(viewportSize.height));
  }

  group('SignUpView single-viewport layout', () {
    final viewports = <({Size size, EdgeInsets safePadding})>[
      (
        size: const Size(412, 920),
        safePadding: const EdgeInsets.only(top: 48, bottom: 34),
      ),
      (
        size: const Size(390, 844),
        safePadding: const EdgeInsets.only(top: 47, bottom: 34),
      ),
      (
        size: const Size(360, 780),
        safePadding: const EdgeInsets.only(top: 32, bottom: 24),
      ),
      (
        size: const Size(360, 640),
        safePadding: const EdgeInsets.only(top: 24, bottom: 16),
      ),
    ];

    for (final viewport in viewports) {
      testWidgets(
        'fits completely without scrolling on ${viewport.size.width.toInt()}x${viewport.size.height.toInt()}',
        (WidgetTester tester) async {
          setViewport(tester, viewport.size);
          await tester.pumpWidget(
            buildApp(padding: viewport.safePadding),
          );
          await tester.pumpAndSettle();

          expectFitsInSingleView(tester, viewport.size);

          // Also stays single-view when validation errors are shown.
          await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
          await tester.pumpAndSettle();
          expect(find.text('Please enter your name'), findsOneWidget);
          expect(find.text('Please enter a valid email'), findsOneWidget);
          expect(
            find.text('Password must be at least 6 characters'),
            findsOneWidget,
          );
          expectFitsInSingleView(tester, viewport.size);
        },
      );
    }

    testWidgets(
      'handles open soft keyboard gracefully without layout overflow',
      (WidgetTester tester) async {
        const size = Size(390, 844);
        setViewport(tester, size);
        await tester.pumpWidget(
          buildApp(
            padding: const EdgeInsets.only(top: 47, bottom: 34),
            viewInsets: const EdgeInsets.only(bottom: 300),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final scrollableState = tester.state<ScrollableState>(
          pageScrollableFinder(),
        );
        expect(scrollableState.position.maxScrollExtent, greaterThan(0));
      },
    );

    testWidgets(
      'supports role switching, password toggle, terms dialog, and form submit',
      (WidgetTester tester) async {
        setViewport(tester, const Size(412, 920));
        await tester.pumpWidget(buildApp());
        await tester.pumpAndSettle();

        final controller = Get.find<AuthController>();
        expect(controller.selectedRole.value, UserRole.consumer);

        await tester.tap(find.text('Salon Partner'));
        await tester.pumpAndSettle();
        expect(controller.selectedRole.value, UserRole.merchant);

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Aarav Stylist');
        await tester.enterText(fields.at(1), 'aarav@naiyo.app');
        await tester.enterText(fields.at(2), 'secret123');

        expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
        await tester.tap(find.byIcon(Icons.visibility_off_outlined));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

        await tester.tap(find.text('Terms & Condition'));
        await tester.pumpAndSettle();
        expect(find.text('Agree'), findsOneWidget);
        await tester.tap(find.text('Agree'));
        await tester.pumpAndSettle();
        expect(controller.agreeToTerms.value, isTrue);

        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
        await tester.pumpAndSettle();
        expect(find.text('Verify Code'), findsOneWidget);
      },
    );

    testWidgets('uses only AppFontSizes tokens in SignUpView', (
      WidgetTester tester,
    ) async {
      setViewport(tester, const Size(412, 920));
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final title = tester.widget<Text>(find.text('Create Account'));
      expect(title.style?.fontSize, AppFontSizes.heading);

      final roleTitle = tester.widget<Text>(find.text('Customer'));
      expect(roleTitle.style?.fontSize, AppFontSizes.body);

      final roleSubtitle = tester.widget<Text>(find.text('Book services'));
      expect(roleSubtitle.style?.fontSize, AppFontSizes.caption);
    });
  });
}
