import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository_impl.dart';
import 'package:naiyo/features/consumer/profile/presentation/views/customer_profile_view.dart';
import 'package:naiyo/features/salon_merchant/account/data/repository/merchant_account_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/views/merchant_account_view.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/splash/data/models/session_destination.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository_impl.dart';

class _TrackingSocialAuthService implements SocialAuthService {
  int signOutCalls = 0;

  @override
  Future<SocialAuthAccount> signIn(SocialAuthProvider provider) async {
    return SocialAuthAccount(
      uid: 'uid_${provider.id}',
      provider: provider,
      email: '${provider.id}@naiyo.app',
      displayName: '${provider.displayName} User',
      idToken: 'jwt_${provider.id}',
    );
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

class _LogoutTrackingApiClient implements ApiClient {
  _LogoutTrackingApiClient({
    this.failProfileAndAccount = false,
    this.throwOnLogout = false,
  });

  final bool failProfileAndAccount;
  final bool throwOnLogout;
  final List<String> postCalls = [];

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    if (failProfileAndAccount) {
      if (path == ApiEndpoints.dashboard) {
        return const ResultError(ServerFailure('Studio not found'));
      }
      return const ResultError(ServerFailure('Session expired'));
    }

    switch (path) {
      case ApiEndpoints.home:
        return const Success({
          'success': true,
          'data': {'currentLocation': 'Jaipur', 'studios': []},
        });
      case ApiEndpoints.rewards:
        return const Success({
          'success': true,
          'data': {
            'coinsBalance': 100,
            'freeSpinsAvailable': 1,
            'wheelPrizes': ['+50 Coins'],
            'referralCode': 'NAIYO-1',
            'referralTitle': 'Refer',
            'referralDescription': 'Earn',
          },
        });
      case ApiEndpoints.bookings:
        return const Success({'success': true, 'data': []});
      case ApiEndpoints.profile:
        return const Success({
          'success': true,
          'data': {
            'name': 'Aarav Mehta',
            'email': 'aarav@naiyo.app',
            'phoneNumber': '9876543210',
            'location': 'Jaipur',
            'gender': 'Male',
            'age': 26,
            'savedPaymentMethod': 'UPI',
            'memberTierLabel': 'Naiyo Plus',
          },
        });
      case ApiEndpoints.dashboard:
        return const Success({
          'success': true,
          'data': {
            'studioName': 'Maison Noir',
            'isVerified': true,
            'isAcceptingBookings': true,
            'activeChairsCount': 1,
            'nextSlot': '4:30 PM',
            'staff': [],
            'activeServicesCount': 4,
            'serviceScorePercent': 96,
            'averageRating': 4.9,
            'reviewCount': 20,
            'isVerificationDone': true,
            'verificationSubtitle': 'Verified',
            'hasUnreadNotifications': false,
            'merchantInitial': 'P',
          },
        });
      case ApiEndpoints.insights:
        return const Success({
          'success': true,
          'data': {
            'period': 'weekly',
            'rankingBadge': 'Top 5%',
            'revenueLabel': 'Weekly Revenue',
            'formattedRevenue': '₹500',
            'revenueDelta': '+10%',
            'completedCuts': 10,
            'onTimeSyncText': '98%',
            'chartTitle': 'Daily',
            'dateRangeLabel': 'This week',
            'bars': [],
            'membershipTitle': 'Partner',
            'membershipDescription': 'Grow',
            'adsTitle': 'Ads',
            'adsSubtitle': 'Reach clients',
          },
        });
      case ApiEndpoints.merchantAccount:
        return const Success({
          'success': true,
          'data': {
            'id': 'merchant-1',
            'merchantName': 'Pranav Sharma',
            'phoneNumber': '9876543211',
            'gender': 'Male',
            'age': 31,
            'balance': 1240.0,
            'coinsBalance': 480,
            'bankAccountMask': 'HDFC ••4821',
            'payoutHistory': [],
          },
        });
      default:
        return const Success({'success': true, 'data': {}});
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    postCalls.add(path);
    if (path == ApiEndpoints.authLogout && throwOnLogout) {
      throw StateError('Network unreachable');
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

void main() {
  tearDown(Get.reset);

  Future<void> seedSessionData(
    InMemoryStorageService storage,
    CurrentLocationService locationService, {
    required String role,
    required String userId,
  }) async {
    await storage.writeString(AppConstants.keyAuthToken, 'jwt-session-token');
    await storage.writeString(AppConstants.keyUserId, userId);
    await storage.writeString(AppConstants.keyUserRole, role);
    await storage.writeString(AppConstants.keyUserName, 'Test User');
    await storage.writeString(AppConstants.keyUserEmail, 'user@naiyo.app');
    await storage.writeString(AppConstants.keyUserPhone, '9876543210');
    await storage.writeString(AppConstants.keyUserLocation, 'Indiranagar');
    await storage.writeString(AppConstants.keyUserLatitude, '12.9716');
    await storage.writeString(AppConstants.keyUserLongitude, '77.5946');
    await storage.writeString(AppConstants.keyUserGender, 'Male');
    await storage.writeString(AppConstants.keyUserAge, '28');
    await storage.writeString(AppConstants.keyUserPhoto, 'https://img/u.png');
    await storage.writeBool(AppConstants.keyOnboardingComplete, true);
    await storage.writeBool(
      AppConstants.keyNotificationPermissionGranted,
      true,
    );
    await storage.writeBool(AppConstants.keyLocationPermissionGranted, true);
    await storage.writeString(
      '${AppConstants.keyMerchantOnboardingDraft}_$userId',
      '{"currentStep":2}',
    );
    await storage.writeString(
      '${AppConstants.keyMerchantOnboardingDraft}_session',
      '{"currentStep":1}',
    );

    await locationService.rememberLocation('Indiranagar');
    await locationService.rememberCoordinates(
      const LocationCoordinates(latitude: 12.9716, longitude: 77.5946),
    );
  }

  void expectAllSessionAndLocalDataFlushed(
    InMemoryStorageService storage,
    CurrentLocationService locationService,
    String userId,
  ) {
    expect(storage.readString(AppConstants.keyAuthToken), isNull);
    expect(storage.readString(AppConstants.keyUserId), isNull);
    expect(storage.readString(AppConstants.keyUserRole), isNull);
    expect(storage.readString(AppConstants.keyUserName), isNull);
    expect(storage.readString(AppConstants.keyUserEmail), isNull);
    expect(storage.readString(AppConstants.keyUserPhone), isNull);
    expect(storage.readString(AppConstants.keyUserLocation), isNull);
    expect(storage.readString(AppConstants.keyUserCurrentLocation), isNull);
    expect(storage.readString(AppConstants.keyUserLatitude), isNull);
    expect(storage.readString(AppConstants.keyUserLongitude), isNull);
    expect(storage.readString(AppConstants.keyUserGender), isNull);
    expect(storage.readString(AppConstants.keyUserAge), isNull);
    expect(storage.readString(AppConstants.keyUserPhoto), isNull);
    expect(storage.readBool(AppConstants.keyOnboardingComplete), isNull);
    expect(
      storage.readBool(AppConstants.keyNotificationPermissionGranted),
      isNull,
    );
    expect(storage.readBool(AppConstants.keyLocationPermissionGranted), isNull);
    expect(
      storage.readString('${AppConstants.keyMerchantOnboardingDraft}_$userId'),
      isNull,
    );
    expect(
      storage.readString('${AppConstants.keyMerchantOnboardingDraft}_session'),
      isNull,
    );
    expect(locationService.rememberedLocation, isNull);
    expect(locationService.rememberedCoordinates, isNull);
  }

  Widget buildApp({
    required String initialRoute,
    required InMemoryStorageService storage,
    required CurrentLocationService locationService,
    required _TrackingSocialAuthService socialAuth,
    required _LogoutTrackingApiClient apiClient,
  }) {
    Get.put<StorageService>(storage, permanent: true);
    Get.put<CurrentLocationService>(locationService, permanent: true);
    Get.put<SocialAuthService>(socialAuth, permanent: true);
    Get.put<ApiClient>(apiClient, permanent: true);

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

  testWidgets(
    'Consumer Profile replaces Back to Sign In with Logout and flushes session & local data',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      final locationService = CurrentLocationService(
        storageService: storage,
        skipPlatformChannel: true,
      );
      await seedSessionData(
        storage,
        locationService,
        role: 'consumer',
        userId: 'cust_1',
      );
      final socialAuth = _TrackingSocialAuthService();
      final apiClient = _LogoutTrackingApiClient();

      await tester.pumpWidget(
        buildApp(
          initialRoute: AppRoutes.customerShell,
          storage: storage,
          locationService: locationService,
          socialAuth: socialAuth,
          apiClient: apiClient,
        ),
      );
      await tester.pumpAndSettle();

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

      expect(find.text('Back to Sign In'), findsNothing);
      expect(find.text('Back to Sign-In'), findsNothing);
      expect(find.text('Logout'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(apiClient.postCalls, contains(ApiEndpoints.authLogout));
      expect(socialAuth.signOutCalls, 1);
      expectAllSessionAndLocalDataFlushed(storage, locationService, 'cust_1');

      expect(find.text('Sign In'), findsNWidgets(2));
      final authController = Get.find<AuthController>();
      expect(authController.nameController.text, isEmpty);
      expect(authController.cityController.text, isEmpty);
      expect(authController.ageController.text, isEmpty);
      expect(authController.selectedGender.value, isNull);
    },
  );

  testWidgets(
    'Salon Merchant More tab replaces Back to Sign In with Logout and flushes session & local data',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      final locationService = CurrentLocationService(
        storageService: storage,
        skipPlatformChannel: true,
      );
      await seedSessionData(
        storage,
        locationService,
        role: 'merchant',
        userId: 'merch_1',
      );
      final socialAuth = _TrackingSocialAuthService();
      final apiClient = _LogoutTrackingApiClient();

      await tester.pumpWidget(
        buildApp(
          initialRoute: AppRoutes.merchantShell,
          storage: storage,
          locationService: locationService,
          socialAuth: socialAuth,
          apiClient: apiClient,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      final merchantScrollable = find.descendant(
        of: find.byType(MerchantAccountView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Logout'),
        200,
        scrollable: merchantScrollable,
      );
      await tester.pumpAndSettle();

      expect(find.text('Back to Sign In'), findsNothing);
      expect(find.text('Back to Sign-In'), findsNothing);
      expect(find.text('Logout'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(apiClient.postCalls, contains(ApiEndpoints.authLogout));
      expect(socialAuth.signOutCalls, 1);
      expectAllSessionAndLocalDataFlushed(storage, locationService, 'merch_1');

      expect(find.text('Sign In'), findsNWidgets(2));
      final authController = Get.find<AuthController>();
      expect(authController.nameController.text, isEmpty);
      expect(authController.cityController.text, isEmpty);
      expect(authController.ageController.text, isEmpty);
      expect(authController.selectedGender.value, isNull);
    },
  );

  testWidgets(
    'Merchant More error fallback shows Logout and flushes session when backend fails',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      final locationService = CurrentLocationService(
        storageService: storage,
        skipPlatformChannel: true,
      );
      await seedSessionData(
        storage,
        locationService,
        role: 'merchant',
        userId: 'merch_err',
      );
      final socialAuth = _TrackingSocialAuthService();
      final apiClient = _LogoutTrackingApiClient(
        failProfileAndAccount: true,
        throwOnLogout: true,
      );

      await tester.pumpWidget(
        buildApp(
          initialRoute: AppRoutes.merchantShell,
          storage: storage,
          locationService: locationService,
          socialAuth: socialAuth,
          apiClient: apiClient,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Studio not found'), findsOneWidget);

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(socialAuth.signOutCalls, 1);
      expectAllSessionAndLocalDataFlushed(storage, locationService, 'merch_err');
      expect(find.text('Sign In'), findsNWidgets(2));
    },
  );

  testWidgets(
    'Consumer Profile error fallback shows Logout and flushes session when backend fails',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      final locationService = CurrentLocationService(
        storageService: storage,
        skipPlatformChannel: true,
      );
      await seedSessionData(
        storage,
        locationService,
        role: 'consumer',
        userId: 'cust_err',
      );
      final socialAuth = _TrackingSocialAuthService();
      final apiClient = _LogoutTrackingApiClient(
        failProfileAndAccount: true,
        throwOnLogout: true,
      );

      await tester.pumpWidget(
        buildApp(
          initialRoute: AppRoutes.customerShell,
          storage: storage,
          locationService: locationService,
          socialAuth: socialAuth,
          apiClient: apiClient,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(socialAuth.signOutCalls, 1);
      expectAllSessionAndLocalDataFlushed(storage, locationService, 'cust_err');
      expect(find.text('Sign In'), findsNWidgets(2));
    },
  );

  test(
    'CustomerProfileRepositoryImpl and MerchantAccountRepositoryImpl reset cached local state on signOut',
    () async {
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyAuthToken, 'tok');

      final profileRepo = CustomerProfileRepositoryImpl(storage);
      await profileRepo.updatePaymentMethod('UPI · aarav@okaxis');
      final beforeProfile = await profileRepo.getProfile();
      beforeProfile.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (p) =>
            expect(p.savedPaymentMethod, 'UPI · aarav@okaxis'),
      );

      expect((await profileRepo.signOut()).isSuccess, isTrue);
      final afterProfile = await profileRepo.getProfile();
      afterProfile.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (p) =>
            expect(p.savedPaymentMethod, 'Apple Pay · Default'),
      );

      await storage.writeString(AppConstants.keyAuthToken, 'tok');
      final accountRepo = MerchantAccountRepositoryImpl(
        storageService: storage,
      );
      await accountRepo.withdrawBalance(240.0);
      final beforeAccount = await accountRepo.getAccount();
      beforeAccount.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (a) => expect(a.walletBalance, 1000.0),
      );

      expect((await accountRepo.signOut()).isSuccess, isTrue);
      final afterAccount = await accountRepo.getAccount();
      afterAccount.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (a) => expect(a.walletBalance, 1240.0),
      );
    },
  );

  test(
    'SharedPreferencesStorageService clears persisted session so next launch routes to landing',
    () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.keyAuthToken: 'persisted-jwt',
        AppConstants.keyUserRole: 'merchant',
        AppConstants.keyOnboardingComplete: true,
        '${AppConstants.keyMerchantOnboardingDraft}_u1': '{"currentStep":3}',
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = SharedPreferencesStorageService(prefs);

      final accountRepo = MerchantAccountRepositoryImpl(storageService: storage);
      expect((await accountRepo.signOut()).isSuccess, isTrue);

      final reloadedPrefs = await SharedPreferences.getInstance();
      expect(reloadedPrefs.getKeys(), isEmpty);

      final splashRepo = SplashRepositoryImpl(
        SharedPreferencesStorageService(reloadedPrefs),
      );
      final destination = await splashRepo.checkSessionStatus();
      destination.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.landing),
      );
    },
  );
}
