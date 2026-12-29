import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/dio_api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/location_access_illustration.dart';

class _GrantedLocationPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> checkLocationPermission() async {
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async {
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    return AppPermissionStatus.granted;
  }
}

class _DeniedLocationPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> checkLocationPermission() async {
    return AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    return AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async {
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    return AppPermissionStatus.granted;
  }
}

class _FakeCurrentLocationService extends CurrentLocationService {
  _FakeCurrentLocationService(this._options);

  final List<DetectedLocationOption> _options;

  @override
  Future<List<DetectedLocationOption>> getCurrentLocationOptions({
    bool forceRefresh = false,
  }) async => _options;
}

void main() {
  tearDown(Get.reset);

  Widget buildApp({
    PermissionService? permissionService,
    CurrentLocationService? currentLocationService,
  }) {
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
          if (currentLocationService != null) {
            Get.replace<CurrentLocationService>(currentLocationService);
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

  test('buildOptionsFromPlacemarks extracts Street, Area, Locality, and City',
      () {
    final options = CurrentLocationService.buildOptionsFromPlacemarks([
      const Placemark(
        thoroughfare: 'JLN Marg',
        subThoroughfare: '14',
        subLocality: 'Malviya Nagar',
        locality: 'Jaipur',
        subAdministrativeArea: 'Jaipur',
        administrativeArea: 'Rajasthan',
      ),
    ]);

    expect(
      options.map((o) => '${o.category}: ${o.value}').toList(),
      [
        'Street: 14 JLN Marg',
        'Area: Malviya Nagar',
        'Locality: Malviya Nagar, Jaipur',
        'City: Jaipur',
      ],
    );
  });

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

  testWidgets(
      'Allow Location Access shows multiple detected choices before filling location field',
      (WidgetTester tester) async {
    setViewport(tester, const Size(412, 920));
    await tester.pumpWidget(
      buildApp(
        permissionService: _GrantedLocationPermissionService(),
        currentLocationService: _FakeCurrentLocationService(const [
          DetectedLocationOption(category: 'Street', value: '142 Mercer St'),
          DetectedLocationOption(category: 'Area', value: 'SoHo'),
          DetectedLocationOption(category: 'Locality', value: 'SoHo, New York'),
          DetectedLocationOption(category: 'City', value: 'New York'),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Allow Location Access'),
    );
    await tester.pumpAndSettle();

    // Detected list appears first before the location text field is shown/set.
    expect(find.text('Select Your Location'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('142 Mercer St'), findsOneWidget);
    expect(find.text('Street'), findsOneWidget);
    expect(find.text('SoHo'), findsOneWidget);
    expect(find.text('Area'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(find.text('Locality'), findsOneWidget);
    expect(find.text('New York'), findsOneWidget);
    expect(find.text('City'), findsOneWidget);

    // Selecting a choice populates the location field for confirmation.
    await tester.tap(find.text('SoHo, New York'));
    await tester.pumpAndSettle();

    expect(find.text('Enter Your Location'), findsOneWidget);
    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(field.controller?.text, 'SoHo, New York');

    await tester.tap(find.widgetWithText(ElevatedButton, 'Confirm Location'));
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
      'Enter Location Manually validates input, submits typed location, and fits small viewport',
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

    // Enter a location manually and confirm
    await tester.enterText(
      find.byType(TextFormField),
      'Williamsburg, Brooklyn',
    );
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

  testWidgets(
      'Sign-in skips permissions and location views when already granted and remembered',
      (WidgetTester tester) async {
    setViewport(tester, const Size(412, 920));
    final storage = InMemoryStorageService();
    await storage.writeBool(AppConstants.keyNotificationPermissionGranted, true);
    await storage.writeBool(AppConstants.keyLocationPermissionGranted, true);
    await storage.writeString(AppConstants.keyUserName, 'Aarav Mehta');
    await storage.writeString(AppConstants.keyUserLocation, 'Indiranagar');
    await storage.writeString(AppConstants.keyUserGender, 'Male');
    await storage.writeString(AppConstants.keyUserAge, '28');

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          initialBinding: InitialBinding(),
          initialRoute: AppRoutes.login,
          getPages: AppPages.routes,
          onInit: () {
            Get.replace<StorageService>(storage);
            Get.replace<PermissionService>(_GrantedLocationPermissionService());
            Get.replace<CurrentLocationService>(
              CurrentLocationService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Enable Permissions'), findsNothing);
    expect(find.text('Your Details'), findsNothing);
    expect(find.text('What is Your Location?'), findsNothing);
    // Login detects the current device location and keeps it separate from the
    // remembered profile city (Indiranagar).
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(find.text('Current Location'), findsOneWidget);
    expect(storage.readString(AppConstants.keyUserLocation), 'Indiranagar');
    expect(
      storage.readString(AppConstants.keyUserCurrentLocation),
      'SoHo, New York',
    );
  });

  testWidgets(
      'Enter Location Manually supports backend Google Places Autocomplete and preserves resolved coordinates',
      (WidgetTester tester) async {
    setViewport(tester, const Size(412, 920));
    final storage = InMemoryStorageService();
    await storage.writeString(AppConstants.keyAuthToken, 'jwt-user');

    final recordedStudioRequests = <Map<String, dynamic>>[];
    final dio = Dio()
      ..httpClientAdapter = _LocationMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
        final body = requestBody.isNotEmpty
            ? jsonDecode(requestBody) as Map<String, dynamic>
            : <String, dynamic>{};

        switch (path) {
          case ApiEndpoints.placesAutocomplete:
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'message': 'Place predictions fetched',
                'data': {
                  'suggestions': [
                    {
                      'type': 'place',
                      'placeId': 'ChIJ_VAISHALI',
                      'description':
                          'Vaishali Nagar, Jaipur, Rajasthan, India',
                      'mainText': 'Vaishali Nagar',
                      'secondaryText': 'Jaipur, Rajasthan, India',
                    },
                  ],
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          case ApiEndpoints.placesDetails:
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'message': 'Place details fetched',
                'data': {
                  'placeId': 'ChIJ_VAISHALI',
                  'latitude': 26.9112,
                  'longitude': 75.7442,
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          case ApiEndpoints.home:
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'message': 'OK',
                'data': {
                  'currentLocation': 'Vaishali Nagar',
                  'openStudiosCount': 1,
                  'featuredOffer': {'id': 'o1', 'title': 'Offer'},
                  'studios': const <Map<String, dynamic>>[],
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          case ApiEndpoints.studios:
            recordedStudioRequests.add(body);
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'message': 'OK',
                'data': [
                  {
                    'id': 'st-vaishali',
                    'name': 'Vaishali Grooming Lounge',
                    'address': 'Vaishali Nagar, Jaipur',
                    'rating': '4.9',
                    'is_verified': 1,
                    'is_accepting_bookings': 1,
                    'starting_price': '45',
                  },
                ],
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          default:
            return ResponseBody.fromString(
              jsonEncode({'success': true, 'message': 'OK', 'data': {}}),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
        }
      });

    final apiClient = DioApiClient(
      storageService: storage,
      baseUrl: 'http://localhost/naiyo_backend/api',
      dio: dio,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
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
            Get.replace<StorageService>(storage);
            Get.replace<CurrentLocationService>(
              CurrentLocationService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.put<ApiClient>(apiClient, permanent: true);
            Get.put<GooglePlacesService>(
              GooglePlacesService(apiClient: apiClient),
              permanent: true,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enter Location Manually'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Vaishali');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Powered by Google'), findsOneWidget);
    expect(find.text('Vaishali Nagar'), findsOneWidget);

    await tester.tap(find.text('Vaishali Nagar'));
    await tester.pumpAndSettle();

    expect(find.text('Vaishali Grooming Lounge'), findsOneWidget);
    expect(recordedStudioRequests.single['action'], 'search');
    expect(recordedStudioRequests.single.containsKey('location'), isFalse);
    expect(recordedStudioRequests.single['latitude'], 26.9112);
    expect(recordedStudioRequests.single['longitude'], 75.7442);
    expect(recordedStudioRequests.single['radius'], 100.0);
  });
}

final class _LocationMockDioAdapter implements HttpClientAdapter {
  _LocationMockDioAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options, String body)
  _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? const <int>[]
        : await requestStream.expand((chunk) => chunk).toList();
    return _handler(options, utf8.decode(bytes));
  }

  @override
  void close({bool force = false}) {}
}
