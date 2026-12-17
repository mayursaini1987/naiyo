import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

class _WidgetFakeSocialAuthService implements SocialAuthService {
  _WidgetFakeSocialAuthService({this.cancelOnApple = false});

  final bool cancelOnApple;
  SocialAuthProvider? invokedProvider;

  @override
  Future<SocialAuthAccount> signIn(SocialAuthProvider provider) async {
    invokedProvider = provider;
    if (cancelOnApple && provider == SocialAuthProvider.apple) {
      throw const SocialAuthCancelledException();
    }
    return SocialAuthAccount(
      uid: 'uid_${provider.id}',
      provider: provider,
      email: '${provider.id}.user@naiyo.app',
      displayName: '${provider.displayName} Tester',
      idToken: 'jwt_${provider.id}',
    );
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  tearDown(Get.reset);

  Widget buildApp() {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.login,
        getPages: AppPages.routes,
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Sign In validates form, toggles visibility, and switches mode',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Pre-filled dummy credentials remain in the login fields
    final authController = Get.find<AuthController>();
    expect(authController.emailController.text, AuthController.dummyLoginEmail);
    expect(
      authController.passwordController.text,
      AuthController.dummyLoginPassword,
    );

    // Clear fields and tap Sign In button -> validation errors shown
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '');
    await tester.enterText(fields.at(1), '');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );

    // Toggle password visibility icon
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    // Switch to Sign Up screen and back
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
    expect(
      find.text(
        'Fill your information below or register\nwith your social account.',
      ),
      findsOneWidget,
    );
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Agree with '), findsOneWidget);
    expect(find.text('Terms & Condition'), findsOneWidget);
    expect(find.text('Or sign up with'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Sign Up'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsNWidgets(2));
  });

  testWidgets('Sign Up screen validates fields, terms agreement, and registers',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    // Empty submit shows name, email, and password errors
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );

    // Fill fields without agreeing to terms -> shows terms error
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'John Doe');
    await tester.enterText(fields.at(1), 'john.doe@naiyo.app');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Please agree with Terms & Condition'), findsOneWidget);

    // Agree to terms and submit -> navigates to Verify Code
    await tester.tap(find.text('Agree with '));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Verify Code'), findsOneWidget);
    expect(find.text('john.doe@naiyo.app'), findsOneWidget);
    expect(find.text("Didn't receive OTP?"), findsOneWidget);
    expect(find.text('Resend code'), findsOneWidget);

    // Tapping Verify without 4 digits shows validation error
    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please enter the 4-digit verification code.'),
      findsOneWidget,
    );

    // Resend code triggers status message
    await tester.tap(find.text('Resend code'));
    await tester.pumpAndSettle();
    expect(
      find.text('Verification code resent to john.doe@naiyo.app'),
      findsWidgets,
    );

    // Enter 4-digit code -> navigates to Permissions with name preserved
    final otpFields = find.byType(TextField);
    expect(otpFields, findsNWidgets(4));
    await tester.enterText(otpFields.at(0), '2');
    await tester.enterText(otpFields.at(1), '8');
    await tester.enterText(otpFields.at(2), '4');
    await tester.enterText(otpFields.at(3), '1');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pumpAndSettle();

    expect(find.text('Permissions'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Your Details'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
  });

  testWidgets(
      'Forgot Password flow verifies code, validates New Password, and resets password',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Without email -> prompts user to enter email
    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter your email above to receive a verification code.'),
      findsWidgets,
    );

    // With valid email -> navigates to Verify Code -> New Password
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'reset@naiyo.app',
    );
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Verify Code'), findsOneWidget);
    expect(find.text('reset@naiyo.app'), findsOneWidget);

    final otpFields = find.byType(TextField);
    await tester.enterText(otpFields.at(0), '1234');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pumpAndSettle();

    expect(find.text('New Password'), findsOneWidget);
    expect(
      find.text(
        'Your new password must be different\nfrom previously used passwords.',
      ),
      findsOneWidget,
    );
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    // Empty submit shows validation errors
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Create New Password'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );
    expect(find.text('Please confirm your password'), findsOneWidget);

    // Mismatched passwords show mismatch error
    final newPasswordFields = find.byType(TextFormField);
    await tester.enterText(newPasswordFields.at(0), 'newpass123');
    await tester.enterText(newPasswordFields.at(1), 'different123');
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Create New Password'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    // Toggle visibility icons independently
    expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.visibility_off_outlined).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Matching passwords -> resets password and returns to Sign In
    await tester.enterText(newPasswordFields.at(1), 'newpass123');
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Create New Password'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsNWidgets(2));
    expect(
      find.text(
        'Password updated successfully. Sign in with your new password.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Sign In succeeds directly with pre-filled dummy credentials',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text(AuthController.dummyLoginEmail), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Permissions'), findsOneWidget);
  });

  testWidgets('Consumer end-to-end flow navigates through onboarding to home',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Enter valid credentials as Consumer -> Permissions
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'consumer@naiyo.app');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    // Permissions -> User Details -> Consumer Shell
    expect(find.text('Permissions'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Your Details'), findsOneWidget);
    expect(find.text('Profile Photo (Optional)'), findsOneWidget);
    expect(find.text('Full Name *'), findsOneWidget);
    expect(find.text('How do you identify yourself *'), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('City / Area *'), findsOneWidget);

    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);

    final nameField = find.widgetWithText(TextFormField, 'Full Name *');
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Aarav Consumer');

    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please select how you identify yourself (Male or Female).'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Male'));
    await tester.tap(find.text('Male'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your age.'), findsOneWidget);

    final ageField = find.widgetWithText(TextFormField, 'Age *');
    await tester.ensureVisible(ageField);
    await tester.enterText(ageField, '26');

    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your city or area.'), findsOneWidget);

    final cityField = find.widgetWithText(TextFormField, 'City / Area *');
    await tester.ensureVisible(cityField);
    await tester.enterText(cityField, 'Indiranagar');

    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);

    // Check Consumer Booking & Profile tabs
    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('View E-Receipt'), findsWidgets);

    await tester.tap(find.text('View E-Receipt').first);
    await tester.pumpAndSettle();
    expect(find.text('Booking Confirmed'), findsOneWidget);
  });

  testWidgets('Salon Merchant end-to-end flow navigates to Studio Verification',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Select Salon Merchant & sign in via email/password -> Permissions -> Studio Verification
    await tester.tap(find.text('Salon Merchant'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'merchant@naiyo.app');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Shared User Details profile screen is also required for Salon Merchants.
    expect(find.text('Your Details'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name *'),
      'Pranav Sharma',
    );
    await tester.ensureVisible(find.text('Female'));
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();
    final ageField = find.widgetWithText(TextFormField, 'Age *');
    await tester.ensureVisible(ageField);
    await tester.enterText(ageField, '30');
    final cityField = find.widgetWithText(TextFormField, 'City / Area *');
    await tester.ensureVisible(cityField);
    await tester.enterText(cityField, 'Jaipur');
    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Studio Verification'), findsOneWidget);

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(verticalScroll, const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Go to Studio Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Maison Noir'), findsOneWidget);

    // Switch through Merchant tabs and jump to Consumer flow
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Pranav Sharma'), findsOneWidget);

    await tester.drag(
      find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Switch to Consumer Flow'));
    await tester.pumpAndSettle();
    expect(find.text('Nearby Studios'), findsOneWidget);
  });

  testWidgets('Social sign-in respects selected Salon Merchant role',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salon Merchant'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Permissions'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Shared User Details profile screen is also required for Salon Merchants.
    expect(find.text('Your Details'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name *'),
      'Pranav Merchant',
    );
    await tester.ensureVisible(find.text('Female'));
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();
    final ageField = find.widgetWithText(TextFormField, 'Age *');
    await tester.ensureVisible(ageField);
    await tester.enterText(ageField, '30');
    final cityField = find.widgetWithText(TextFormField, 'City / Area *');
    await tester.ensureVisible(cityField);
    await tester.enterText(cityField, 'Jaipur');
    await tester.ensureVisible(find.text('Complete Setup'));
    await tester.tap(find.text('Complete Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Studio Verification'), findsOneWidget);
  });

  testWidgets(
      'Social buttons render Apple and Google and prefill Consumer details',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final fakeSocial = _WidgetFakeSocialAuthService(cancelOnApple: true);
    Get.put<SocialAuthService>(fakeSocial);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Continue with Apple'), findsOneWidget);
    expect(find.bySemanticsLabel('Continue with Google'), findsOneWidget);
    expect(find.bySemanticsLabel('Continue with Facebook'), findsNothing);

    // Cancelled Apple sign-in stays on Sign In without showing an error banner
    await tester.tap(find.bySemanticsLabel('Continue with Apple'));
    await tester.pumpAndSettle();
    expect(fakeSocial.invokedProvider, SocialAuthProvider.apple);
    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text('Sign-in was cancelled.'), findsNothing);

    // Google sign-in succeeds and pre-fills User Details
    await tester.tap(find.bySemanticsLabel('Continue with Google'));
    await tester.pumpAndSettle();
    expect(fakeSocial.invokedProvider, SocialAuthProvider.google);
    expect(find.text('Permissions'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Your Details'), findsOneWidget);
    expect(find.text('Google Tester'), findsOneWidget);
    expect(find.text('Email (Optional)'), findsNothing);
    expect(find.text('google.user@naiyo.app'), findsNothing);
    expect(
      Get.find<AuthController>().emailController.text,
      'google.user@naiyo.app',
    );
  });
}
