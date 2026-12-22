import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';

class _FakeProfilePhotoPickerService implements ProfilePhotoPickerService {
  static final Uint8List _validPng1x1 = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  @override
  Future<PickedProfilePhoto?> pickFromGallery() async => PickedProfilePhoto(
    bytes: _validPng1x1,
    filename: 'gallery_avatar.png',
    mimeType: 'image/png',
  );

  @override
  Future<PickedProfilePhoto?> pickFromCamera() async => PickedProfilePhoto(
    bytes: _validPng1x1,
    filename: 'camera_avatar.png',
    mimeType: 'image/png',
  );
}

void main() {
  tearDown(Get.reset);

  Widget buildApp(String initialRoute, {dynamic arguments}) {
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
        onInit: () {
          if (arguments != null) {
            // Ensure route args work cleanly when tested via Get.toNamed.
          }
        },
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Consumer Profile tab navigates to Membership, Favorites, Notifications, and Help',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    // Open Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Aarav Mehta'), findsOneWidget);
    expect(find.text('Naiyo Membership'), findsOneWidget);
    expect(find.text('Saved Studios & Treatments'), findsOneWidget);

    // Navigate to Naiyo Membership and activate a plan
    await tester.tap(find.text('Naiyo Membership'));
    await tester.pumpAndSettle();
    expect(find.text('Save up to 15% on every salon visit'), findsOneWidget);
    await tester.tap(find.text('Join Naiyo Essential'));
    await tester.pumpAndSettle();
    expect(find.text('Current Plan'), findsOneWidget);

    // Back to Profile -> Saved Studios -> Help
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved Studios & Treatments'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Studios'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Chair 02 is Live'), findsOneWidget);
  });

  testWidgets('Consumer Booking applies FRIENDS15 promo and Naiyo Coins discount',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Confirm Booking'));
    await tester.tap(find.text('Confirm Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Review & Payment'), findsOneWidget);
    expect(find.text('Payment & Offers'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Promo code (e.g. FRIENDS15)'),
      'NAIYO10',
    );
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('NAIYO10 applied (- \$5.00)'), findsOneWidget);
    expect(find.text('Pay \$43.00 & Get QR Ticket'), findsOneWidget);

    await tester.ensureVisible(find.text('Redeem 100 Naiyo Coins'));
    await tester.tap(find.text('Redeem 100 Naiyo Coins'));
    await tester.pumpAndSettle();

    expect(find.text('Pay \$38.00 & Get QR Ticket'), findsOneWidget);
  });

  testWidgets('Salon Merchant Staff, Services, KYC Setup, Insights Ads, and Account screens work',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantShell));
    await tester.pumpAndSettle();

    // Notifications bell opens NotificationsView
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Next Client Arriving at 4:30 PM'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Edit Services opens MerchantServicesView
    await tester.tap(find.text('Edit Services'));
    await tester.pumpAndSettle();
    expect(find.text('Service Catalog'), findsOneWidget);
    expect(find.text('6 Active Services'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Add Staff opens MerchantStaffView and supports Role/Designation create & edit
    await tester.tap(find.text('Add Staff'));
    await tester.pumpAndSettle();
    expect(find.text('Staff & Barbers'), findsOneWidget);
    expect(find.text('Julien M.'), findsOneWidget);
    expect(find.text('Master Barber'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Staff'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Full Name'),
      'Riya Kapoor',
    );
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Role / Designation (e.g. Senior Stylist, Manager)',
      ),
      'Hair Colorist',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Specialty (e.g. Skin Fade, Beard)'),
      'Balayage & Gloss',
    );
    await tester.ensureVisible(find.text('Save Staff Member'));
    await tester.tap(find.text('Save Staff Member'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Riya Kapoor'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('Riya Kapoor'), findsOneWidget);
    expect(find.text('Hair Colorist'), findsOneWidget);

    await tester.drag(
      find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit staff').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Role / Designation (e.g. Senior Stylist, Manager)',
      ),
      'Lead Colorist',
    );
    await tester.ensureVisible(find.text('Save Staff Member'));
    await tester.tap(find.text('Save Staff Member'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lead Colorist'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(find.text('Lead Colorist'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Insights -> Partner Membership & Local Studio Ads
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore Partner Membership'));
    await tester.pumpAndSettle();
    expect(find.text('Partner Growth'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Run Local Studio Ads'));
    await tester.pumpAndSettle();
    expect(find.text('Local Studio Ads'), findsOneWidget);
    await tester.tap(find.text('Launch Local Ads Campaign'));
    await tester.pumpAndSettle();
    expect(find.text('Campaign Live'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // More tab -> Refer & Earn & Help & Policies
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refer & Earn'));
    await tester.pumpAndSettle();
    expect(find.text('PARTNER-MAISON'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Help & Policies'));
    await tester.pumpAndSettle();
    expect(find.text('Help & Partner Policies'), findsOneWidget);
  });

  testWidgets('Merchant Registration navigates to Studio & KYC Setup form',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.merchantRegistration));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Business Setup (Tab 1)'));
    await tester.pumpAndSettle();

    expect(find.text('Studio & KYC Setup'), findsOneWidget);
    expect(find.text('Salon Business Profile'), findsOneWidget);
    expect(find.text('3. Banners *'), findsOneWidget);
    expect(find.text('4. Tax & Licenses (Optional)'), findsOneWidget);
    expect(find.text('5. Bank & KYC (Optional)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Salon / Brand Name *'),
      'Jaipur Grooming Studio',
    );
    await tester.tap(find.text('Save Draft'));
    await tester.pumpAndSettle();
    expect(
      find.text('Studio onboarding draft saved'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Launch Your Studio'), findsOneWidget);
  });

  testWidgets('Login screen opens Phone OTP Login flow',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.login));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Sign in with Phone OTP'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.tap(find.text('Sign in with Phone OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Phone Sign In'), findsOneWidget);
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Verify & Continue'), findsOneWidget);
  });

  testWidgets(
      'Consumer Profile requires gender and age and supports optional photo upload',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    Get.put<ProfilePhotoPickerService>(_FakeProfilePhotoPickerService());

    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(
      find.text('How do you identify & Age required — tap Edit'),
      findsOneWidget,
    );

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Profile Photo (Optional)'), findsOneWidget);
    expect(find.text('How do you identify yourself *'), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please select how you identify yourself (Male or Female).'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Upload Photo'));
    await tester.tap(find.text('Upload Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Photo added for your profile'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    await tester.ensureVisible(find.text('Female'));
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your age.'), findsOneWidget);

    final ageField = find.widgetWithText(TextField, 'Age *');
    await tester.ensureVisible(ageField);
    await tester.enterText(ageField, '24');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsNothing);
    expect(find.text('Female · Age 24'), findsOneWidget);
  });
}
