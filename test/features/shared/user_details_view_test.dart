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
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';

class _ConfigurablePermissionService implements PermissionService {
  _ConfigurablePermissionService({required this.granted});

  final bool granted;

  @override
  Future<AppPermissionStatus> checkLocationPermission() async =>
      granted ? AppPermissionStatus.granted : AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestLocationPermission() async =>
      granted ? AppPermissionStatus.granted : AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async =>
      granted ? AppPermissionStatus.granted : AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async =>
      granted ? AppPermissionStatus.granted : AppPermissionStatus.denied;
}

class _PrefilledConsumerApiClient implements ApiClient {
  _PrefilledConsumerApiClient({
    required this.userPayload,
    this.onCompleteProfile,
  });

  final Map<String, dynamic> userPayload;
  final VoidCallback? onCompleteProfile;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    return const ResultError(ServerFailure('Unexpected GET'));
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    if (path == ApiEndpoints.authLogin) {
      return Success({
        'success': true,
        'message': 'OK',
        'data': {'token': 'jwt_prefilled', 'user': userPayload},
      });
    }
    if (path == ApiEndpoints.authCompleteProfile) {
      onCompleteProfile?.call();
      return Success({
        'success': true,
        'message': 'OK',
        'data': {...userPayload, 'isOnboardingComplete': true},
      });
    }
    if (path == ApiEndpoints.home) {
      return Success({
        'success': true,
        'message': 'OK',
        'data': {
          'currentLocation': userPayload['city'] ?? 'Jaipur',
          'openStudiosCount': 0,
          'featuredOffer': {'id': 'o1', 'title': 'Offer'},
          'studios': const <Map<String, dynamic>>[],
        },
      });
    }
    return Success({'success': true, 'message': 'OK', 'data': {}});
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    return const ResultError(ServerFailure('Unexpected PUT'));
  }
}

void main() {
  tearDown(Get.reset);

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget buildApp({
    required InMemoryStorageService storage,
    PermissionService? permissionService,
    ApiClient? apiClient,
    String initialRoute = AppRoutes.login,
  }) {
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
          Get.replace<StorageService>(storage);
          if (permissionService != null) {
            Get.replace<PermissionService>(permissionService);
          }
          Get.replace<CurrentLocationService>(
            CurrentLocationService(
              storageService: storage,
              skipPlatformChannel: true,
            ),
          );
          if (apiClient != null) {
            Get.put<ApiClient>(apiClient, permanent: true);
          }
        },
      ),
    );
  }

  testWidgets(
    'UserDetailsView enforces all fields except Profile Photo and completes without photo',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyUserId, 'usr_1');
      await storage.writeString(AppConstants.keyUserPhone, '9876543210');
      await storage.writeString(AppConstants.keyUserRole, 'consumer');

      await tester.pumpWidget(
        buildApp(storage: storage, initialRoute: AppRoutes.userDetails),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your Details'), findsOneWidget);
      expect(find.text('Profile Photo (Optional)'), findsOneWidget);
      expect(find.text('Full Name *'), findsOneWidget);
      expect(find.text('How do you identify yourself *'), findsOneWidget);
      expect(find.text('Age *'), findsOneWidget);
      expect(find.text('City / Area *'), findsOneWidget);

      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your full name.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name *'),
        'Riya Sen',
      );
      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please select how you identify yourself (Male or Female).'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Female'));
      await tester.tap(find.text('Female'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your age.'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Age *'), '25');
      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your city or area.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'City / Area *'),
        'Jaipur',
      );
      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();

      expect(find.text('Your Details'), findsNothing);
      expect(find.text('Nearby Studios'), findsOneWidget);
      expect(storage.readString(AppConstants.keyUserName), 'Riya Sen');
      expect(storage.readString(AppConstants.keyUserGender), 'Female');
      expect(storage.readString(AppConstants.keyUserAge), '25');
      expect(storage.readString(AppConstants.keyUserLocation), 'Jaipur');
      expect(storage.readBool(AppConstants.keyOnboardingComplete), isTrue);
    },
  );

  testWidgets(
    'Consumer skips UserDetailsView after PermissionsView when all mandatory fields are already filled',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      var completeProfileCalls = 0;
      final apiClient = _PrefilledConsumerApiClient(
        userPayload: {
          'id': 'usr_prefilled',
          'phoneNumber': '9876543210',
          'role': 'consumer',
          'name': 'Riya Sen',
          'email': 'test@naiyo.app',
          'city': 'Jaipur',
          'gender': 'Female',
          'age': 25,
          'isOnboardingComplete': true,
        },
        onCompleteProfile: () => completeProfileCalls++,
      );

      await tester.pumpWidget(
        buildApp(
          storage: storage,
          permissionService: _ConfigurablePermissionService(granted: false),
          apiClient: apiClient,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Permissions'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Your Details'), findsNothing);
      expect(find.text('Nearby Studios'), findsOneWidget);
      expect(completeProfileCalls, 0);
    },
  );

  testWidgets(
    'Consumer still sees UserDetailsView when any mandatory field is missing',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyUserName, 'Riya Sen');
      await storage.writeString(AppConstants.keyUserGender, 'Female');
      await storage.writeString(AppConstants.keyUserAge, '25');

      await tester.pumpWidget(
        buildApp(
          storage: storage,
          permissionService: _ConfigurablePermissionService(granted: true),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Your Details'), findsOneWidget);
      expect(find.text('Riya Sen'), findsOneWidget);

      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your city or area.'), findsOneWidget);
    },
  );

  testWidgets(
    'Consumer is redirected away from UserDetailsView if opened once details are already filled',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyUserId, 'usr_done');
      await storage.writeString(AppConstants.keyUserPhone, '9876543210');
      await storage.writeString(AppConstants.keyUserRole, 'consumer');
      await storage.writeString(AppConstants.keyUserName, 'Riya Sen');
      await storage.writeString(AppConstants.keyUserGender, 'Female');
      await storage.writeString(AppConstants.keyUserAge, '25');
      await storage.writeString(AppConstants.keyUserLocation, 'Jaipur');
      await storage.writeBool(AppConstants.keyOnboardingComplete, true);

      await tester.pumpWidget(
        buildApp(storage: storage, initialRoute: AppRoutes.userDetails),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your Details'), findsNothing);
      expect(find.text('Nearby Studios'), findsOneWidget);
    },
  );
}
