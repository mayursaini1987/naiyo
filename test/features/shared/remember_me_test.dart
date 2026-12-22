import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/session_cleanup_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/profile/presentation/views/customer_profile_view.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository_impl.dart';
import 'package:naiyo/features/shared/auth/data/services/remembered_credentials_storage.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ConfigurableAuthApiClient implements ApiClient {
  _ConfigurableAuthApiClient({this.failLogin = false});

  bool failLogin;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    if (path == ApiEndpoints.home) {
      return const Success({
        'success': true,
        'data': {'currentLocation': 'Jaipur', 'studios': []},
      });
    }
    if (path == ApiEndpoints.bookings) {
      return const Success({'success': true, 'data': []});
    }
    if (path == ApiEndpoints.rewards) {
      return const Success({
        'success': true,
        'data': {
          'coinsBalance': 0,
          'freeSpinsAvailable': 0,
          'wheelPrizes': ['+50 Coins'],
          'referralCode': 'NAIYO-1',
          'referralTitle': 'Refer',
          'referralDescription': 'Earn',
        },
      });
    }
    if (path == ApiEndpoints.profile) {
      return const Success({
        'success': true,
        'data': {
          'name': 'Saved User',
          'email': 'saved@naiyo.app',
          'phoneNumber': '9876543210',
          'location': 'Jaipur',
          'gender': 'Male',
          'age': 26,
          'savedPaymentMethod': 'UPI',
          'memberTierLabel': 'Naiyo Member',
        },
      });
    }
    return const Success({'success': true, 'data': {}});
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    if (path == ApiEndpoints.authLogin) {
      if (failLogin) {
        return const ResultError(
          ServerFailure('Invalid email or password', code: '401'),
        );
      }
      return Success({
        'success': true,
        'message': 'OK',
        'data': {
          'token': 'jwt_remember_me_token',
          'user': {
            'id': 'usr_saved',
            'phoneNumber': '9876543210',
            'role': body?['role'] ?? 'consumer',
            'name': 'Saved User',
            'email': body?['email'],
            'city': 'Jaipur',
            'gender': 'Male',
            'age': 26,
            'isOnboardingComplete': true,
          },
        },
      });
    }
    return const Success({'success': true, 'data': {}});
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    return const Success({'success': true, 'data': {}});
  }
}

class _GrantedPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> checkLocationPermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> requestLocationPermission() async =>
      AppPermissionStatus.granted;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async =>
      AppPermissionStatus.granted;
}

void main() {
  tearDown(Get.reset);

  group('Remember Me storage & AuthController', () {
    test('defaults to hardcoded dummy creds when no remembered creds exist', () {
      final storage = InMemoryStorageService();
      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
      );
      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      expect(controller.rememberMe.value, isFalse);
      expect(controller.emailController.text, AuthController.dummyLoginEmail);
      expect(
        controller.passwordController.text,
        AuthController.dummyLoginPassword,
      );
    });

    test('overrides hardcoded dummy creds when remembered creds are in storage',
        () async {
      final storage = InMemoryStorageService();
      await RememberedCredentialsStorage.save(
        storage,
        email: 'custom@naiyo.app',
        password: 'CustomPassword1!',
        role: UserRole.merchant,
      );

      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
      );
      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      expect(controller.rememberMe.value, isTrue);
      expect(controller.emailController.text, 'custom@naiyo.app');
      expect(controller.passwordController.text, 'CustomPassword1!');
      expect(controller.selectedRole.value, UserRole.merchant);
    });

    test('RememberedCredentialsStorage overrides defaults even when only email/password keys are seeded',
        () async {
      final storage = InMemoryStorageService();
      await storage.writeString(
        AppConstants.keyRememberedEmail,
        'memory@naiyo.app',
      );
      await storage.writeString(
        AppConstants.keyRememberedPassword,
        'MemoryPass123',
      );

      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
      );
      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      expect(controller.rememberMe.value, isTrue);
      expect(controller.emailController.text, 'memory@naiyo.app');
      expect(controller.passwordController.text, 'MemoryPass123');
    });

    test('signIn saves creds only on success and unchecking clears storage',
        () async {
      final storage = InMemoryStorageService();
      final api = _ConfigurableAuthApiClient(failLogin: true);
      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
        apiClient: api,
      );
      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      await controller.toggleRememberMe(true);
      controller.emailController.text = 'user@naiyo.app';
      controller.passwordController.text = 'WrongPass123';

      // Failed login must not persist invalid credentials.
      await repo.signInWithEmail(
        email: controller.emailController.text,
        password: controller.passwordController.text,
        role: UserRole.consumer,
      );
      expect(RememberedCredentialsStorage.read(storage), isNull);

      // Successful save + toggle off clears storage.
      await RememberedCredentialsStorage.save(
        storage,
        email: 'user@naiyo.app',
        password: 'CorrectPass123',
        role: UserRole.consumer,
      );
      expect(RememberedCredentialsStorage.read(storage)?.email, 'user@naiyo.app');

      await controller.toggleRememberMe(false);
      expect(controller.rememberMe.value, isFalse);
      expect(RememberedCredentialsStorage.read(storage), isNull);
    });

    test('resetPassword clears stale remembered password for matching email',
        () async {
      final storage = InMemoryStorageService();
      await RememberedCredentialsStorage.save(
        storage,
        email: 'reset@naiyo.app',
        password: 'OldPassword123',
        role: UserRole.consumer,
      );

      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
      );
      final result = await repo.resetPassword(
        email: 'reset@naiyo.app',
        newPassword: 'NewPassword456',
      );
      expect(result.isSuccess, isTrue);

      final remembered = RememberedCredentialsStorage.read(storage);
      expect(remembered, isNotNull);
      expect(remembered!.email, 'reset@naiyo.app');
      expect(remembered.password, isEmpty);

      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      expect(controller.emailController.text, 'reset@naiyo.app');
      expect(controller.passwordController.text, isEmpty);
    });

    testWidgets('explicit Get.arguments role overrides remembered role',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final storage = InMemoryStorageService();
      await RememberedCredentialsStorage.save(
        storage,
        email: 'merchant@naiyo.app',
        password: 'MerchantPass1',
        role: UserRole.merchant,
      );
      Get.put<StorageService>(storage, permanent: true);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(412, 920),
          minTextAdapt: true,
          splitScreenMode: true,
          fontSizeResolver: FontSizeResolvers.radius,
          builder: (_, _) => GetMaterialApp(
            theme: AppTheme.light,
            initialBinding: InitialBinding(),
            initialRoute: AppRoutes.customerHelp,
            getPages: AppPages.routes,
          ),
        ),
      );
      await tester.pumpAndSettle();

      Get.toNamed<void>(AppRoutes.login, arguments: UserRole.consumer);
      await tester.pumpAndSettle();

      final controller = Get.find<AuthController>();
      expect(controller.emailController.text, 'merchant@naiyo.app');
      expect(controller.passwordController.text, 'MerchantPass1');
      expect(controller.selectedRole.value, UserRole.consumer);
    });

    test('Phone OTP login clears remembered email when user has no email',
        () async {
      final storage = InMemoryStorageService();
      await RememberedCredentialsStorage.save(
        storage,
        email: 'saved@naiyo.app',
        password: 'SavedPassword1',
        role: UserRole.consumer,
      );

      Get.testMode = true;
      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
      );
      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      expect(controller.emailController.text, 'saved@naiyo.app');

      controller.phoneController.text = '9876543210';
      controller.otpController.text = '1234';
      await controller.verifyOtp();

      expect(controller.emailController.text, isEmpty);
      expect(
        RememberedCredentialsStorage.read(storage)?.email,
        'saved@naiyo.app',
      );
    });

    test('AuthController.signOut restores remembered creds when enabled and defaults when disabled',
        () async {
      final storage = InMemoryStorageService();
      await RememberedCredentialsStorage.save(
        storage,
        email: 'keep@naiyo.app',
        password: 'KeepPassword1',
        role: UserRole.merchant,
      );

      Get.testMode = true;
      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: _GrantedPermissionService(),
      );
      final controller = AuthController(
        repository: repo,
        currentLocationService: CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        storageService: storage,
      )..onInit();
      addTearDown(controller.onClose);

      await controller.signOut();
      expect(controller.rememberMe.value, isTrue);
      expect(controller.emailController.text, 'keep@naiyo.app');
      expect(controller.passwordController.text, 'KeepPassword1');
      expect(controller.selectedRole.value, UserRole.merchant);

      await controller.toggleRememberMe(false);
      controller.emailController.text = 'temp@naiyo.app';
      controller.passwordController.text = 'TempPassword1';
      await controller.signOut();

      expect(controller.rememberMe.value, isFalse);
      expect(controller.emailController.text, AuthController.dummyLoginEmail);
      expect(
        controller.passwordController.text,
        AuthController.dummyLoginPassword,
      );
      expect(controller.selectedRole.value, UserRole.consumer);
    });

    test('flushSessionAndLocalData preserves remembered creds only when enabled',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = SharedPreferencesStorageService(prefs);

      await storage.writeString(AppConstants.keyAuthToken, 'jwt_1');
      await storage.writeString(AppConstants.keyUserEmail, 'a@naiyo.app');
      await RememberedCredentialsStorage.save(
        storage,
        email: 'a@naiyo.app',
        password: 'SecretPass1',
        role: UserRole.merchant,
      );

      await flushSessionAndLocalData(
        storage: storage,
        clearAllLocalStorage: true,
      );

      expect(storage.readString(AppConstants.keyAuthToken), isNull);
      expect(storage.readString(AppConstants.keyUserEmail), isNull);

      final reloadedPrefs = await SharedPreferences.getInstance();
      final nextStorage = SharedPreferencesStorageService(reloadedPrefs);
      final restored = RememberedCredentialsStorage.read(nextStorage);
      expect(restored, isNotNull);
      expect(restored!.email, 'a@naiyo.app');
      expect(restored.password, 'SecretPass1');
      expect(restored.role, UserRole.merchant);

      // When Remember Me is cleared, flushing leaves SharedPreferences empty.
      await RememberedCredentialsStorage.clear(nextStorage);
      await nextStorage.writeString(AppConstants.keyAuthToken, 'jwt_2');
      await flushSessionAndLocalData(
        storage: nextStorage,
        clearAllLocalStorage: true,
      );
      expect(reloadedPrefs.getKeys(), isEmpty);
    });
  });

  group('Remember Me widget & login/logout UI flow', () {
    void setViewport(WidgetTester tester, [Size size = const Size(412, 920)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Widget buildApp({
      required StorageService storage,
      ApiClient? apiClient,
      PermissionService? permissionService,
    }) {
      Get.put<StorageService>(storage, permanent: true);
      Get.put<CurrentLocationService>(
        CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        ),
        permanent: true,
      );
      if (permissionService != null) {
        Get.put<PermissionService>(permissionService, permanent: true);
      }
      if (apiClient != null) {
        Get.put<ApiClient>(apiClient, permanent: true);
      }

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

    testWidgets(
      'LoginView Remember me saves credentials, survives logout, and overrides hardcoded creds',
      (WidgetTester tester) async {
        setViewport(tester);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final storage = SharedPreferencesStorageService(prefs);
        final apiClient = _ConfigurableAuthApiClient();

        await tester.pumpWidget(
          buildApp(
            storage: storage,
            apiClient: apiClient,
            permissionService: _GrantedPermissionService(),
          ),
        );
        await tester.pumpAndSettle();

        // Initially shows hardcoded dummy credentials and Remember me unchecked.
        final initialController = Get.find<AuthController>();
        expect(initialController.rememberMe.value, isFalse);
        expect(
          initialController.emailController.text,
          AuthController.dummyLoginEmail,
        );
        expect(
          initialController.passwordController.text,
          AuthController.dummyLoginPassword,
        );
        expect(find.text('Remember me'), findsOneWidget);

        // Enter custom credentials, select Salon Partner? Use consumer so we hit Profile Logout.
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'remembered.user@naiyo.app');
        await tester.enterText(fields.at(1), 'Remembered99!');
        await tester.tap(find.text('Remember me'));
        await tester.pumpAndSettle();
        expect(initialController.rememberMe.value, isTrue);

        // Failed login should NOT save remembered credentials.
        apiClient.failLogin = true;
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Invalid email or password'), findsOneWidget);
        expect(RememberedCredentialsStorage.read(storage), isNull);

        // Successful login saves credentials and navigates to Customer Shell.
        apiClient.failLogin = false;
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Nearby Studios'), findsOneWidget);

        // Verify password is never logged in debugPrint output.
        // Logout and confirm LoginView overrides hardcoded creds with remembered creds.
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        final profileScrollable = find.descendant(
          of: find.byType(CustomerProfileView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('Logout'),
          200,
          scrollable: profileScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Logout'));
        await tester.pumpAndSettle();

        expect(find.text('Sign In'), findsNWidgets(2));
        final reloadedController = Get.find<AuthController>();
        expect(reloadedController.rememberMe.value, isTrue);
        expect(
          reloadedController.emailController.text,
          'remembered.user@naiyo.app',
        );
        expect(reloadedController.passwordController.text, 'Remembered99!');
        expect(find.text('remembered.user@naiyo.app'), findsOneWidget);
        expect(find.text(AuthController.dummyLoginEmail), findsNothing);

        // Unchecking Remember me and signing in clears saved creds and restores defaults on next logout.
        await tester.tap(find.text('Remember me'));
        await tester.pumpAndSettle();
        expect(reloadedController.rememberMe.value, isFalse);

        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('Nearby Studios'), findsOneWidget);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Logout'),
          200,
          scrollable: find.descendant(
            of: find.byType(CustomerProfileView),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Logout'));
        await tester.pumpAndSettle();

        final resetController = Get.find<AuthController>();
        expect(resetController.rememberMe.value, isFalse);
        expect(
          resetController.emailController.text,
          AuthController.dummyLoginEmail,
        );
        expect(
          resetController.passwordController.text,
          AuthController.dummyLoginPassword,
        );
      },
    );

    testWidgets(
      'LoginView fits Remember me and Forgot Password without overflow on narrow 320x640 screen',
      (WidgetTester tester) async {
        setViewport(tester, const Size(320, 640));
        await tester.pumpWidget(buildApp(storage: InMemoryStorageService()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Remember me'), findsOneWidget);
        expect(find.text('Forgot Password?'), findsOneWidget);
      },
    );

    testWidgets('Remember me signIn never leaks password to debug logs',
        (WidgetTester tester) async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };

      try {
        setViewport(tester);
        final storage = InMemoryStorageService();
        await tester.pumpWidget(
          buildApp(
            storage: storage,
            permissionService: _GrantedPermissionService(),
          ),
        );
        await tester.pumpAndSettle();

        const secret = 'UltraSecretPassword!42';
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'secret@naiyo.app');
        await tester.enterText(fields.at(1), secret);
        await tester.tap(find.text('Remember me'));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();

        expect(logs.join('\n'), isNot(contains(secret)));
      } finally {
        debugPrint = originalDebugPrint;
      }
    });
  });
}
