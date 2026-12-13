import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/theme/app_theme.dart';

void main() {
  tearDown(Get.reset);

  final allowedFontSizes = <double>{
    AppFontSizes.caption,
    AppFontSizes.body,
    AppFontSizes.heading,
  };

  group('AppFontSizes compliance', () {
    test('AppFontSizes exposes strictly three constants (12, 14, 18)', () {
      expect(AppFontSizes.caption, 12.0);
      expect(AppFontSizes.body, 14.0);
      expect(AppFontSizes.heading, 18.0);

      final source = File('lib/core/constants/app_font_sizes.dart')
          .readAsStringSync();
      final declaredConstants = RegExp(
        r'static\s+const\s+double\s+(\w+)\s*=',
      ).allMatches(source).map((m) => m.group(1)!).toList();

      expect(declaredConstants, ['caption', 'body', 'heading']);
    });

    test('AppTheme uses only the three AppFontSizes constants', () {
      ScreenUtil.configure(
        data: const MediaQueryData(size: Size(412, 920)),
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
      );
      final theme = AppTheme.light;

      void expectAllowed(TextStyle? style, String label) {
        expect(
          style?.fontSize,
          isIn(allowedFontSizes),
          reason: '$label fontSize (${style?.fontSize}) must be one of $allowedFontSizes',
        );
      }

      void checkTextTheme(TextTheme t, String prefix) {
        expectAllowed(t.displayLarge, '$prefix.displayLarge');
        expectAllowed(t.displayMedium, '$prefix.displayMedium');
        expectAllowed(t.displaySmall, '$prefix.displaySmall');
        expectAllowed(t.headlineLarge, '$prefix.headlineLarge');
        expectAllowed(t.headlineMedium, '$prefix.headlineMedium');
        expectAllowed(t.headlineSmall, '$prefix.headlineSmall');
        expectAllowed(t.titleLarge, '$prefix.titleLarge');
        expectAllowed(t.titleMedium, '$prefix.titleMedium');
        expectAllowed(t.titleSmall, '$prefix.titleSmall');
        expectAllowed(t.bodyLarge, '$prefix.bodyLarge');
        expectAllowed(t.bodyMedium, '$prefix.bodyMedium');
        expectAllowed(t.bodySmall, '$prefix.bodySmall');
        expectAllowed(t.labelLarge, '$prefix.labelLarge');
        expectAllowed(t.labelMedium, '$prefix.labelMedium');
        expectAllowed(t.labelSmall, '$prefix.labelSmall');
      }

      checkTextTheme(theme.textTheme, 'textTheme');
      checkTextTheme(theme.primaryTextTheme, 'primaryTextTheme');

      expectAllowed(theme.appBarTheme.titleTextStyle, 'appBar.titleTextStyle');
      expectAllowed(theme.appBarTheme.toolbarTextStyle, 'appBar.toolbarTextStyle');
      expectAllowed(theme.inputDecorationTheme.hintStyle, 'input.hintStyle');
      expectAllowed(theme.inputDecorationTheme.labelStyle, 'input.labelStyle');
      expectAllowed(
        theme.inputDecorationTheme.floatingLabelStyle,
        'input.floatingLabelStyle',
      );
      expectAllowed(theme.inputDecorationTheme.helperStyle, 'input.helperStyle');
      expectAllowed(theme.inputDecorationTheme.prefixStyle, 'input.prefixStyle');
      expectAllowed(theme.inputDecorationTheme.suffixStyle, 'input.suffixStyle');
      expectAllowed(theme.inputDecorationTheme.counterStyle, 'input.counterStyle');
      expectAllowed(theme.inputDecorationTheme.errorStyle, 'input.errorStyle');
      expectAllowed(
        theme.elevatedButtonTheme.style?.textStyle?.resolve({}),
        'elevatedButton',
      );
      expectAllowed(
        theme.filledButtonTheme.style?.textStyle?.resolve({}),
        'filledButton',
      );
      expectAllowed(
        theme.outlinedButtonTheme.style?.textStyle?.resolve({}),
        'outlinedButton',
      );
      expectAllowed(
        theme.textButtonTheme.style?.textStyle?.resolve({}),
        'textButton',
      );
      expectAllowed(theme.snackBarTheme.contentTextStyle, 'snackBar');
      expectAllowed(theme.dialogTheme.titleTextStyle, 'dialog.title');
      expectAllowed(theme.dialogTheme.contentTextStyle, 'dialog.content');
      expectAllowed(
        theme.bottomNavigationBarTheme.selectedLabelStyle,
        'bottomNav.selected',
      );
      expectAllowed(
        theme.bottomNavigationBarTheme.unselectedLabelStyle,
        'bottomNav.unselected',
      );
      expectAllowed(theme.tabBarTheme.labelStyle, 'tabBar.label');
      expectAllowed(
        theme.tabBarTheme.unselectedLabelStyle,
        'tabBar.unselected',
      );
      expectAllowed(theme.chipTheme.labelStyle, 'chip.label');
      expectAllowed(theme.chipTheme.secondaryLabelStyle, 'chip.secondaryLabel');
      expectAllowed(theme.listTileTheme.titleTextStyle, 'listTile.title');
      expectAllowed(theme.listTileTheme.subtitleTextStyle, 'listTile.subtitle');
      expectAllowed(
        theme.listTileTheme.leadingAndTrailingTextStyle,
        'listTile.leadingTrailing',
      );
      expectAllowed(theme.tooltipTheme.textStyle, 'tooltip');
      expectAllowed(theme.popupMenuTheme.textStyle, 'popupMenu');
      expectAllowed(theme.dropdownMenuTheme.textStyle, 'dropdownMenu');
    });

    test('All Dart files in lib/ reference only the three AppFontSizes constants', () {
      final libDir = Directory('lib');
      final dartFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

      final appFontSizeRef = RegExp(r'\bAppFontSizes\.([a-zA-Z0-9_]+)\b');
      final allowedTokens = {'caption', 'body', 'heading'};

      for (final file in dartFiles) {
        final normalizedPath = file.path.replaceAll('\\', '/');
        if (normalizedPath == 'lib/core/constants/app_font_sizes.dart') {
          continue;
        }

        final content = file.readAsStringSync();
        for (final match in appFontSizeRef.allMatches(content)) {
          final token = match.group(1)!;
          expect(
            allowedTokens.contains(token),
            isTrue,
            reason:
                '$normalizedPath uses deprecated/unknown token AppFontSizes.$token',
          );
        }

        final lines = content.split('\n');
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (RegExp(r'\bfontSize\s*:').hasMatch(line)) {
            expect(
              line.contains('AppFontSizes.caption') ||
                  line.contains('AppFontSizes.body') ||
                  line.contains('AppFontSizes.heading'),
              isTrue,
              reason:
                  '$normalizedPath:${i + 1} sets fontSize without one of the 3 AppFontSizes constants: ${line.trim()}',
            );
            expect(
              line.contains('*'),
              isFalse,
              reason:
                  '$normalizedPath:${i + 1} multiplies a font size constant: ${line.trim()}',
            );
          }
        }
      }
    });

    testWidgets('Rendered app screens resolve every text widget to 12, 14, or 18', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      void assertRenderedTextFontSizes(String routeLabel) {
        for (final element in find.byType(RichText).evaluate()) {
          final isIcon = find
              .ancestor(
                of: find.byWidget(element.widget),
                matching: find.byType(Icon),
              )
              .evaluate()
              .isNotEmpty;
          if (isIcon) continue;

          final renderObject = element.renderObject;
          if (renderObject is! RenderParagraph) continue;

          void visitSpan(InlineSpan span, double? parentSize) {
            if (span is TextSpan) {
              final family = span.style?.fontFamily;
              if (family == 'MaterialIcons' || family == 'CupertinoIcons') {
                return;
              }
              final effectiveSize = span.style?.fontSize ?? parentSize;
              if ((span.text ?? '').isNotEmpty) {
                expect(
                  effectiveSize,
                  isIn(allowedFontSizes),
                  reason:
                      '[$routeLabel] Text "${span.text}" resolved to fontSize $effectiveSize',
                );
              }
              final children = span.children;
              if (children != null) {
                for (final child in children) {
                  visitSpan(child, effectiveSize);
                }
              }
            }
          }

          visitSpan(renderObject.text, null);
        }

        for (final editable in tester.widgetList<EditableText>(
          find.byType(EditableText),
        )) {
          expect(
            editable.style.fontSize,
            isIn(allowedFontSizes),
            reason:
                '[$routeLabel] EditableText resolved to fontSize ${editable.style.fontSize}',
          );
        }
      }

      final routesToCheck = <String>[
        AppRoutes.landing,
        AppRoutes.onboarding,
        AppRoutes.login,
        AppRoutes.phoneLogin,
        AppRoutes.signUp,
        AppRoutes.verifyCode,
        AppRoutes.newPassword,
        AppRoutes.permissions,
        AppRoutes.locationAccess,
        AppRoutes.userDetails,
        AppRoutes.notifications,
        AppRoutes.customerShell,
        AppRoutes.customerLocation,
        AppRoutes.customerSalonDetail,
        AppRoutes.customerBooking,
        AppRoutes.customerServiceSession,
        AppRoutes.customerMembership,
        AppRoutes.customerFavorites,
        AppRoutes.customerHelp,
        AppRoutes.merchantRegistration,
        AppRoutes.merchantShopSetup,
        AppRoutes.merchantShell,
        AppRoutes.merchantStaff,
        AppRoutes.merchantServices,
        AppRoutes.merchantPartnerMembership,
        AppRoutes.merchantLocalAds,
        AppRoutes.merchantPayouts,
        AppRoutes.merchantReferEarn,
        AppRoutes.merchantHelpPolicies,
      ];

      for (final route in routesToCheck) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        Get.reset();
        await tester.pumpWidget(
          ScreenUtilInit(
            key: UniqueKey(),
            designSize: const Size(412, 920),
            minTextAdapt: true,
            splitScreenMode: true,
            fontSizeResolver: FontSizeResolvers.radius,
            builder: (_, _) => GetMaterialApp(
              theme: AppTheme.light,
              initialBinding: InitialBinding(),
              initialRoute: route,
              getPages: AppPages.routes,
            ),
          ),
        );
        await tester.pumpAndSettle();
        assertRenderedTextFontSizes(route);
      }
    });
  });
}
