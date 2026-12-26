import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/merchant_shop_setup_view.dart';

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

  const fullDetails = StudioOnboardingDetails(
    businessProfile: StudioBusinessProfile(
      studioName: 'The Saffron Chair Studio',
      salonCategory: 'Unisex Studio',
      openingDate: '2021-06-15',
      phoneNumber: '+91 9876543210',
      totalChairs: 6,
    ),
    location: StudioLocationDetails(
      addressLine1: 'Shop 12, Gulmohar Arcade',
      locality: 'C-Scheme',
      city: 'Jaipur',
      state: 'Rajasthan',
      pincode: '302001',
    ),
    media: StudioBannerMedia(
      primaryBannerUrl: 'https://example.com/cover.jpg',
      storefrontPhotoUrl: 'https://example.com/front.jpg',
      sliderImages: [
        StudioSliderImage(imageUrl: 'https://example.com/1.jpg'),
        StudioSliderImage(imageUrl: 'https://example.com/2.jpg'),
        StudioSliderImage(imageUrl: 'https://example.com/3.jpg'),
      ],
    ),
    compliance: IndianBusinessCompliance(
      legalBusinessName: 'The Saffron Chair Studios Private Limited',
      panNumber: 'AAACN4920R',
      shopActNumber: 'RJ/JPR/2021/441',
      hygieneSigned: true,
    ),
    banking: IndianBankSettlementDetails(
      accountHolderName: 'Meera Rathore',
      bankName: 'HDFC Bank',
      accountNumber: '123456782345',
      ifscCode: 'HDFC0001234',
    ),
    ownerKyc: OwnerIdentityKyc(
      signatoryName: 'Meera Rathore',
      kycIdNumber: '123456784321',
    ),
  );

  testWidgets('View 2 hides Preview Studio Dashboard and Continue until all details are filled', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantRegistration));
    await tester.pumpAndSettle();

    expect(find.text('Launch Your Studio'), findsOneWidget);
    expect(find.text('Welcome · Salon Partner'), findsOneWidget);
    expect(find.text('Draft · Not Live'), findsOneWidget);
    expect(find.textContaining('mandatory steps ready'), findsNothing);

    expect(find.text('STEP 1 · STUDIO & BANNERS'), findsOneWidget);
    expect(find.text('3 Required'), findsOneWidget);
    expect(find.text('Business Name & Hours'), findsOneWidget);
    expect(find.text('Salon Address & PIN'), findsOneWidget);
    expect(find.text('Upload 3+ Banner Photos'), findsOneWidget);

    expect(find.text('STEP 2 · SERVICES & STAFF'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('12 selected · Edit'), findsOneWidget);
    expect(find.text('Barbers'), findsOneWidget);
    expect(find.text('Add team roster'), findsOneWidget);

    await tester.ensureVisible(find.text('Bank & Owner KYC'));
    expect(find.text('STEP 3 · TAX, BANK & KYC'), findsOneWidget);
    expect(find.text('2 Required'), findsOneWidget);
    expect(find.text('Tax & Municipal Licenses'), findsOneWidget);
    expect(find.text('Bank & Owner KYC'), findsOneWidget);
    expect(find.text("Won't Block Launch"), findsNothing);

    expect(find.text('Start Business Setup (Tab 1)'), findsOneWidget);
    expect(find.text('Preview Studio Dashboard'), findsNothing);
    expect(find.text('Continue'), findsNothing);

    // Ensure every rendered text strictly adheres to AppFontSizes tokens.
    final allowed = <double>{
      AppFontSizes.caption,
      AppFontSizes.body,
      AppFontSizes.heading,
    };
    for (final element in find.byType(RichText).evaluate()) {
      final isIcon = find
          .ancestor(
            of: find.byWidget(element.widget),
            matching: find.byType(Icon),
          )
          .evaluate()
          .isNotEmpty;
      if (isIcon) continue;
      final ro = element.renderObject;
      if (ro is! RenderParagraph) continue;
      void visit(InlineSpan span, double? parentSize) {
        if (span is TextSpan) {
          final family = span.style?.fontFamily;
          if (family == 'MaterialIcons' || family == 'CupertinoIcons') return;
          final size = span.style?.fontSize ?? parentSize;
          if ((span.text ?? '').isNotEmpty) {
            expect(size, isIn(allowed));
          }
          for (final child in span.children ?? const <InlineSpan>[]) {
            visit(child, size);
          }
        }
      }

      visit(ro.text, null);
    }
  });

  testWidgets('Editing selected services updates count from overview', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantShell));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verification'));
    await tester.pumpAndSettle();
    expect(find.text('Launch Your Studio'), findsOneWidget);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Select Studio Services'), findsOneWidget);

    await tester.ensureVisible(find.text('Kids Haircut'));
    await tester.tap(find.text('Kids Haircut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save (11)'));
    await tester.pumpAndSettle();

    expect(find.text('11 selected · Edit'), findsOneWidget);
  });

  testWidgets('Tapping overview rows jumps directly to matching Studio & KYC tab', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantRegistration));
    await tester.pumpAndSettle();

    // Tapping Upload 3+ Banner Photos jumps straight to Tab 2 (Banners).
    await tester.tap(find.text('Upload 3+ Banner Photos'));
    await tester.pumpAndSettle();
    expect(find.text('Studio & KYC Setup'), findsOneWidget);
    expect(
      find.textContaining('Mandatory: Upload 1 Cover Banner'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tapping Tax & Municipal Licenses jumps straight to Tab 3 (Compliance).
    await tester.ensureVisible(find.text('Tax & Municipal Licenses'));
    await tester.tap(find.text('Tax & Municipal Licenses'));
    await tester.pumpAndSettle();
    expect(
      find.text('Indian Business Entity & Tax (Optional for now)'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tapping Bank & Owner KYC jumps straight to Tab 4 (Banking & KYC).
    await tester.ensureVisible(find.text('Bank & Owner KYC'));
    await tester.tap(find.text('Bank & Owner KYC'));
    await tester.pumpAndSettle();
    expect(
      find.text('Indian Bank Settlement Account (Optional for now)'),
      findsOneWidget,
    );
  });

  testWidgets('Completing all details shows Continue button and transitions to Dashboard', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    final storage = InMemoryStorageService();
    Get.put<StorageService>(storage);

    // Step 1 complete (3/5): Step 3 remains mandatory and Preview Dashboard stays hidden.
    const step1Draft = StudioOnboardingDetails(
      businessProfile: StudioBusinessProfile(
        studioName: 'The Saffron Chair Studio',
        salonCategory: 'Unisex Studio',
        openingDate: '2021-06-15',
        phoneNumber: '+91 9876543210',
        totalChairs: 6,
      ),
      location: StudioLocationDetails(
        addressLine1: 'Shop 12, Gulmohar Arcade',
        locality: 'C-Scheme',
        city: 'Jaipur',
        state: 'Rajasthan',
        pincode: '302001',
      ),
      media: StudioBannerMedia(
        primaryBannerUrl: 'https://example.com/cover.jpg',
        storefrontPhotoUrl: 'https://example.com/front.jpg',
        sliderImages: [
          StudioSliderImage(imageUrl: 'https://example.com/1.jpg'),
          StudioSliderImage(imageUrl: 'https://example.com/2.jpg'),
          StudioSliderImage(imageUrl: 'https://example.com/3.jpg'),
        ],
      ),
    );
    await storage.writeString('user_name', 'Meera Rathore');
    await storage.writeString(
      MerchantRegistrationController.localDraftStorageKey(storage),
      jsonEncode({
        'currentStep': 3,
        'details': step1Draft.toRegistrationPayload(
          submitForVerification: false,
        ),
      }),
    );

    await tester.pumpWidget(buildApp(AppRoutes.merchantRegistration));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Meera · Salon Partner'), findsOneWidget);
    expect(find.text('Draft · Not Live'), findsOneWidget);
    expect(find.text('All Done'), findsOneWidget);
    expect(find.text('2 Required'), findsOneWidget);
    expect(find.text('Add Tax & Licenses (Tab 4)'), findsOneWidget);
    expect(find.text('Preview Studio Dashboard'), findsNothing);
    expect(find.text('Continue'), findsNothing);

    // Simulate returning from the 5-tab wizard after completing all 5 sections.
    final controller = Get.find<MerchantRegistrationController>();
    controller.markReturnedFromSetup();
    await controller.submitFullOnboarding(fullDetails);
    await tester.pumpAndSettle();

    expect(find.text('Studio Verification'), findsOneWidget);
    expect(find.text('Welcome, Meera · Salon Partner'), findsOneWidget);
    expect(find.text('In Review'), findsOneWidget);
    expect(find.text('All Done'), findsNWidgets(2));
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Preview Studio Dashboard'), findsNothing);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Maison Noir'), findsOneWidget);
  });

  testWidgets('Skips overview straight to Dashboard when all details are already filled', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    final storage = InMemoryStorageService();
    Get.put<StorageService>(storage);
    await storage.writeString(
      MerchantRegistrationController.localDraftStorageKey(storage),
      jsonEncode({
        'currentStep': 4,
        'details': fullDetails.toRegistrationPayload(
          submitForVerification: false,
        ),
      }),
    );

    await tester.pumpWidget(buildApp(AppRoutes.merchantRegistration));
    await tester.pumpAndSettle();

    expect(find.text('Launch Your Studio'), findsNothing);
    expect(find.text('Maison Noir'), findsOneWidget);
  });

  testWidgets('Shows Update button on final step when registration is already completed', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    final storage = InMemoryStorageService();
    Get.put<StorageService>(storage);
    await storage.writeBool(
      MerchantRegistrationController.mandatoryDetailsCompleteStorageKey(
        storage,
      ),
      true,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          home: const MerchantShopSetupView(initialStep: 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Complete Registration'), findsNothing);
  });

  testWidgets('Shows Complete Registration button on final step when registration is not completed', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    final storage = InMemoryStorageService();
    Get.put<StorageService>(storage);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          home: const MerchantShopSetupView(initialStep: 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Complete Registration'), findsOneWidget);
    expect(find.text('Update'), findsNothing);
  });
}
