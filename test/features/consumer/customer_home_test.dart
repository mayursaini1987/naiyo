import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/dio_api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/category_chips_row.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/featured_offer_card.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/offer_showcase_section.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/studio_card.dart';

void main() {
  tearDown(Get.reset);

  Widget buildCustomerHomeApp() {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.customerShell,
        getPages: AppPages.routes,
      ),
    );
  }

  testWidgets('Consumer Home renders top bar, studios, and nav bar without hardcoded offers',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    expect(find.text('Current Location'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(find.byType(CategoryChipsRow), findsNothing);
    expect(find.byType(FeaturedOfferCard), findsNothing);
    expect(find.byType(OfferShowcaseSection), findsNothing);
    expect(find.text('Offers for you'), findsNothing);
    expect(find.text('Acne\nTreatment'), findsNothing);

    final verticalScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );

    await tester.scrollUntilVisible(
      find.text('Maison Noir Grooming'),
      250,
      scrollable: verticalScrollable,
    );
    expect(find.text('Nearby Studios'), findsOneWidget);
    expect(find.text('12 open now'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Verified Studio'), findsNothing);
    expect(find.text('Cuts from'), findsNothing);
    final firstCard = find.byType(StudioCard).first;
    expect(
      find.descendant(of: firstCard, matching: find.text('0.6 km away')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('Available seats')),
      findsNothing,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('Available staff')),
      findsNothing,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('Haircut base price')),
      findsOneWidget,
    );
    expect(find.text('₹38'), findsOneWidget);
    expect(find.text('Book Now'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Atelier Lumière'),
      250,
      scrollable: verticalScrollable,
    );
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('₹45'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Reward'), findsOneWidget);
    expect(find.text('Booking'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Search filters nearby studios',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Atelier');
    await tester.pumpAndSettle();

    expect(find.text('Atelier Lumière'), findsWidgets);
    expect(find.text('Maison Noir Grooming'), findsNothing);
  });

  testWidgets('Home cards display dynamic relatable images and react to category and gallery interactions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    expect(find.byType(FeaturedOfferCard), findsNothing);

    // First StudioCard renders Maison Noir interior and photo counter 1/4
    final firstStudioCard = find.byType(StudioCard).first;
    final studioImageFinder = find.descendant(
      of: firstStudioCard,
      matching: find.byType(Image),
    );
    expect(studioImageFinder, findsWidgets);
    final initialStudioImage = tester.widget<Image>(studioImageFinder.first).image as AssetImage;
    expect(initialStudioImage.assetName, 'assets/images/home/studio_maison_noir.jpg');
    expect(
      find.descendant(of: firstStudioCard, matching: find.text('1/4')),
      findsOneWidget,
    );

    // Swipe gallery on first StudioCard -> advances to 2/4
    final studioPageView = find.descendant(
      of: firstStudioCard,
      matching: find.byType(PageView),
    );
    await tester.drag(studioPageView, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: firstStudioCard, matching: find.text('2/4')),
      findsOneWidget,
    );

    // Selecting Beard Ritual via controller dynamically switches StudioCard lead image
    final controller = Get.find<CustomerHomeController>();
    controller.selectCategory(StudioCategory.beardRitual);
    await tester.pumpAndSettle();

    final beardStudioImage = tester.widget<Image>(studioImageFinder.first).image as AssetImage;
    expect(beardStudioImage.assetName, 'assets/images/home/service_beard_ritual.jpg');
    expect(
      find.descendant(of: firstStudioCard, matching: find.text('1/4')),
      findsOneWidget,
    );
  });

  testWidgets('Tapping Current Location opens EnterLocationView and updates Home location',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    expect(find.text('SoHo, New York'), findsOneWidget);

    await tester.tap(find.text('SoHo, New York'));
    await tester.pumpAndSettle();

    expect(find.text('Enter Your Location'), findsOneWidget);
    expect(find.text('Use my current location'), findsOneWidget);
    expect(find.text('SEARCH RESULT'), findsOneWidget);
    expect(find.text('Golden Avenue'), findsOneWidget);

    // Search narrows results and displays clear button
    await tester.enterText(find.byType(TextField), 'Golden');
    await tester.pumpAndSettle();

    expect(find.text('Golden Avenue'), findsWidgets);
    expect(find.text('Williamsburg, Brooklyn'), findsNothing);
    expect(find.byTooltip('Clear location search'), findsOneWidget);

    // Clear restores all location suggestions
    await tester.tap(find.byTooltip('Clear location search'));
    await tester.pumpAndSettle();
    expect(find.text('Williamsburg, Brooklyn'), findsOneWidget);

    // Selecting a location result updates Consumer Home top bar
    await tester.tap(find.text('Golden Avenue'));
    await tester.pumpAndSettle();

    expect(find.text('Golden Avenue'), findsOneWidget);
    expect(find.text('Nearby Studios'), findsOneWidget);

    // Re-open and tap Use my current location
    await tester.tap(find.text('Golden Avenue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
  });

  testWidgets(
      'Tapping a salon card opens Saloon Detail screen with its info, favorite toggle, and Book Now navigation',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    // Scroll to and tap the first salon item in the list
    await tester.scrollUntilVisible(
      find.text('Maison Noir Grooming'),
      250,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Maison Noir Grooming')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maison Noir Grooming'));
    await tester.pumpAndSettle();

    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Precision Cuts & Signature Grooming'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.text('(128 reviews)'), findsOneWidget);
    expect(find.text('142 Mercer St, SoHo, New York'), findsOneWidget);
    expect(find.text('What We Offer'), findsOneWidget);
    expect(find.text('Haircut & Fade'), findsOneWidget);
    expect(find.text('Beard Sculpt'), findsOneWidget);
    expect(find.text('Hot Towel'), findsOneWidget);
    expect(find.text('Scalp Detox'), findsOneWidget);
    expect(find.text('About Salon'), findsOneWidget);
    expect(find.text('Meet Our Barbers'), findsOneWidget);
    expect(find.text('Master Barber'), findsOneWidget);
    expect(find.text('Senior Stylist'), findsOneWidget);
    expect(find.text('₹38'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Book Now'), findsOneWidget);

    // Toggle favorite button
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    await tester.tap(find.byTooltip('Favorite salon'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    // Back returns to Home, and re-opening keeps favorite state
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Nearby Studios'), findsOneWidget);

    await tester.tap(find.text('Maison Noir Grooming'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    // Book Now navigates to CustomerBookingView for Maison Noir Grooming
    await tester.tap(find.widgetWithText(ElevatedButton, 'Book Now'));
    await tester.pumpAndSettle();
    expect(find.text('Book Appointment'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Service summary'), findsOneWidget);
  });

  testWidgets('Tapping a different salon shows its specific details on small viewports',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Atelier Lumière'),
      250,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.ensureVisible(find.text('Atelier Lumière'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atelier Lumière'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('Editorial Styling & Botanical Care'), findsOneWidget);
    expect(find.text('(94 reviews)'), findsOneWidget);
    expect(find.text('78 Franklin St, Tribeca, New York'), findsOneWidget);
    expect(find.text('₹45'), findsOneWidget);
  });

  testWidgets(
      'Home offers showcase renders admin offers, filters audience, favorites, and opens booking',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorageService();
    await storage.writeString(AppConstants.keyUserLatitude, '26.9124');
    await storage.writeString(AppConstants.keyUserLongitude, '75.7873');
    await storage.writeString(AppConstants.keyUserLocation, 'Jaipur');

    final dio = Dio()
      ..httpClientAdapter = _HomeMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');

        switch (path) {
          case ApiEndpoints.home:
            return _homeJsonEnvelope({
              'currentLocation': 'Jaipur',
              'openStudiosCount': 1,
              'featuredOffer': const <String, dynamic>{},
              'studios': const <Map<String, dynamic>>[],
            });
          case ApiEndpoints.offers:
            return _homeJsonEnvelope({
              'location': 'Jaipur',
              'offers': [
                {
                  'id': 'offer_glow',
                  'title': 'Festive Glow',
                  'subtitle': 'Flat 30% off all services',
                  'discountLabel': '30% OFF',
                  'promoCode': 'GLOW30',
                  'targetScope': 'global',
                  'isGlobal': true,
                  'location': null,
                  'imageUrl': '',
                },
                {
                  'id': 'offer_acne',
                  'title': 'Acne Treatment',
                  'subtitle': 'Clear, calm & healthy skin',
                  'discountLabel': '20% OFF',
                  'promoCode': 'SKIN20',
                  'targetScope': 'location',
                  'isGlobal': false,
                  'location': 'Jaipur',
                  'imageUrl': '',
                },
              ],
            });
          case ApiEndpoints.studios:
            if (options.method == 'GET') {
              return _homeJsonEnvelope({
                'id': 'st-1',
                'name': 'Maison Noir Grooming',
                'services': const <Map<String, dynamic>>[],
              });
            }
            return _homeJsonEnvelope([
              {
                'id': 'st-1',
                'name': 'Maison Noir Grooming',
                'address': '142 Mercer St, SoHo, New York',
                'city': 'Jaipur',
                'rating': 4.9,
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': 40,
              },
            ]);
          default:
            return _homeJsonEnvelope(const <String, dynamic>{});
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
          initialRoute: AppRoutes.customerShell,
          getPages: AppPages.routes,
          onInit: () {
            Get.replace<StorageService>(storage);
            Get.replace<PermissionService>(
              DefaultPermissionService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.replace<CurrentLocationService>(
              CurrentLocationService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.put<ApiClient>(apiClient, permanent: true);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Offers for you'), findsOneWidget);
    final showcase = find.byType(OfferShowcaseSection);
    expect(showcase, findsOneWidget);

    // First admin offer is displayed with title, subtitle, and promo code.
    expect(
      find.descendant(of: showcase, matching: find.text('Festive Glow')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: showcase,
        matching: find.text('Flat 30% off all services'),
      ),
      findsOneWidget,
    );
    expect(find.text('GLOW30'), findsOneWidget);

    // Audience tabs are derived from the loaded admin offers.
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Global'), findsOneWidget);
    expect(find.text('Nearby'), findsOneWidget);
    expect(find.text('Personal'), findsNothing);

    // Swipe carousel to the second admin offer (location-targeted).
    final showcasePageView = find.descendant(
      of: showcase,
      matching: find.byType(PageView),
    );
    await tester.drag(showcasePageView, const Offset(-380, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: showcase, matching: find.text('Acne Treatment')),
      findsOneWidget,
    );
    expect(find.text('SKIN20'), findsOneWidget);

    // Filter to Global offers -> only Festive Glow remains.
    await tester.tap(find.text('Global'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: showcase, matching: find.text('Festive Glow')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: showcase, matching: find.text('Acne Treatment')),
      findsNothing,
    );

    // Switch to Nearby -> location-targeted offer from admin is shown.
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: showcase, matching: find.text('Acne Treatment')),
      findsOneWidget,
    );

    // Toggle favorite heart on offer card.
    final favTooltip = find.descendant(
      of: showcase,
      matching: find.byTooltip('Favorite offer'),
    );
    expect(favTooltip, findsOneWidget);
    await tester.tap(favTooltip);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: showcase,
        matching: find.byTooltip('Remove favorite'),
      ),
      findsOneWidget,
    );
    expect(Get.find<CustomerHomeController>().favoriteOfferIds, contains('offer_acne'));

    // Book Now on the offer card opens the consumer booking route.
    final bookNowBtn = find.descendant(
      of: showcase,
      matching: find.text('Book Now'),
    );
    await tester.tap(bookNowBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.customerBooking);
  });

  testWidgets(
      'Consumer login to Home searches studios strictly by lat and lng and updates coordinates on location change',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorageService();
    await storage.writeBool(AppConstants.keyNotificationPermissionGranted, true);
    await storage.writeBool(AppConstants.keyLocationPermissionGranted, true);
    await storage.writeString(AppConstants.keyUserGender, 'Male');
    await storage.writeString(AppConstants.keyUserAge, '26');

    final studioSearchBodies = <Map<String, dynamic>>[];
    final dio = Dio()
      ..httpClientAdapter = _HomeMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
        final body = requestBody.isNotEmpty
            ? jsonDecode(requestBody) as Map<String, dynamic>
            : <String, dynamic>{};

        switch (path) {
          case ApiEndpoints.authLogin:
            return _homeJsonEnvelope({
              'token': 'tok-consumer',
              'user': {
                'id': 'u-consumer',
                'phoneNumber': '9876543210',
                'role': 'consumer',
                'name': 'Aarav',
                'email': 'consumer@naiyo.app',
                'city': 'Jaipur',
                'gender': 'Male',
                'age': 26,
                'isOnboardingComplete': true,
              },
            });
          case ApiEndpoints.home:
            expect(options.uri.queryParameters.containsKey('location'), isFalse);
            expect(options.uri.queryParameters['latitude'], isNotNull);
            expect(options.uri.queryParameters['longitude'], isNotNull);
            return _homeJsonEnvelope({
              'currentLocation': 'Jaipur',
              'openStudiosCount': 1,
              'featuredOffer': {'id': 'o1', 'title': 'Offer'},
              'studios': const <Map<String, dynamic>>[],
            });
          case ApiEndpoints.studios:
            if (options.method == 'GET') {
              return _homeJsonEnvelope({
                'id': options.uri.queryParameters['id'],
                'services': [
                  {'name': 'Haircut', 'gender': 'male', 'base_price': 275},
                  {'name': 'Haircut', 'gender': 'female', 'base_price': 425},
                ],
              });
            }
            studioSearchBodies.add(body);
            final lat = (body['latitude'] as num).toDouble();
            final studioName = lat > 42
                ? 'Golden Coast Cuts'
                : 'Jaipur Royal Blade';
            return _homeJsonEnvelope([
              {
                'id': lat > 42 ? 'st-golden' : 'st-jaipur',
                'name': studioName,
                'address': lat > 42 ? 'Golden Avenue' : 'C-Scheme, Jaipur',
                'city': lat > 42 ? 'Golden Avenue' : 'Jaipur',
                'rating': '4.9',
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': '40',
              },
            ]);
          default:
            return _homeJsonEnvelope(const <String, dynamic>{});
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
          initialRoute: AppRoutes.login,
          getPages: AppPages.routes,
          onInit: () {
            Get.replace<StorageService>(storage);
            Get.replace<PermissionService>(
              DefaultPermissionService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.replace<CurrentLocationService>(
              CurrentLocationService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.put<ApiClient>(apiClient, permanent: true);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(studioSearchBodies.length, 1);
    expect(find.text('₹275'), findsOneWidget);
    expect(find.text('₹425'), findsNothing);
    expect(studioSearchBodies.first['action'], 'search');
    expect(studioSearchBodies.first.containsKey('location'), isFalse);
    // Login detects the current device location instead of using the profile city.
    expect(studioSearchBodies.first['latitude'], 40.7233);
    expect(studioSearchBodies.first['longitude'], -74.003);
    expect(storage.readString(AppConstants.keyUserLocation), 'Jaipur');
    expect(
      storage.readString(AppConstants.keyUserCurrentLocation),
      'SoHo, New York',
    );

    // Selecting another location updates coordinates and re-queries studios by lat/lng only.
    await tester.tap(find.text('SoHo, New York'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Golden Avenue'));
    await tester.pumpAndSettle();

    expect(studioSearchBodies.length, 2);
    expect(studioSearchBodies.last.containsKey('location'), isFalse);
    expect(studioSearchBodies.last['latitude'], 43.9106);
    expect(studioSearchBodies.last['longitude'], -69.8206);
    expect(find.text('Golden Coast Cuts'), findsWidgets);
    // Selecting a new current location does not overwrite the profile city.
    expect(storage.readString(AppConstants.keyUserLocation), 'Jaipur');
    expect(
      storage.readString(AppConstants.keyUserCurrentLocation),
      'Golden Avenue',
    );
  });

  testWidgets(
      'EnterLocationView geocodes custom typed location to lat/lng and rejects unresolved queries',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorageService();
    await storage.writeString(AppConstants.keyUserLatitude, '26.9124');
    await storage.writeString(AppConstants.keyUserLongitude, '75.7873');
    await storage.writeString(AppConstants.keyUserLocation, 'Jaipur');

    final studioSearchBodies = <Map<String, dynamic>>[];
    final dio = Dio()
      ..httpClientAdapter = _HomeMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
        final body = requestBody.isNotEmpty
            ? jsonDecode(requestBody) as Map<String, dynamic>
            : <String, dynamic>{};

        switch (path) {
          case ApiEndpoints.home:
            return _homeJsonEnvelope({
              'currentLocation': 'Jaipur',
              'openStudiosCount': 1,
              'featuredOffer': {'id': 'o1', 'title': 'Offer'},
              'studios': const <Map<String, dynamic>>[],
            });
          case ApiEndpoints.studios:
            if (options.method == 'GET') {
              return _homeJsonEnvelope({
                'id': options.uri.queryParameters['id'],
                'services': const [],
              });
            }
            studioSearchBodies.add(body);
            final lat = (body['latitude'] as num).toDouble();
            return _homeJsonEnvelope([
              {
                'id': lat < 20 ? 'st-blr' : 'st-jpr',
                'name': lat < 20 ? 'Indiranagar Studio' : 'Jaipur Studio',
                'address': lat < 20 ? 'Indiranagar, Bengaluru' : 'Jaipur',
                'rating': '4.8',
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': '40',
              },
            ]);
          default:
            return _homeJsonEnvelope(const <String, dynamic>{});
        }
      });

    final apiClient = DioApiClient(
      storageService: storage,
      baseUrl: 'http://localhost/naiyo_backend/api',
      dio: dio,
    );
    final fakeGeocoding = _TestGeocodingClient({
      'Indiranagar, Bengaluru': const [
        geo.Location(latitude: 12.9784, longitude: 77.6408),
      ],
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          initialBinding: InitialBinding(),
          initialRoute: AppRoutes.customerShell,
          getPages: AppPages.routes,
          onInit: () {
            Get.replace<StorageService>(storage);
            Get.replace<CurrentLocationService>(
              CurrentLocationService(
                storageService: storage,
                geocodingClient: fakeGeocoding,
                skipPlatformChannel: true,
              ),
            );
            Get.put<ApiClient>(apiClient, permanent: true);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jaipur Studio'), findsOneWidget);
    expect(studioSearchBodies.single['latitude'], 26.9124);
    expect(studioSearchBodies.single['longitude'], 75.7873);

    await tester.tap(find.text('Jaipur'));
    await tester.pumpAndSettle();

    // Unresolvable custom location shows an error and does NOT trigger a text search.
    await tester.enterText(find.byType(TextField), 'Nowhere Place 999');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search studios near "Nowhere Place 999"'));
    await tester.pumpAndSettle();

    expect(studioSearchBodies.length, 1);
    expect(
      find.textContaining('Could not find coordinates for "Nowhere Place 999"'),
      findsOneWidget,
    );

    // Valid custom location resolves lat/lng and searches ONLY using lat/lng.
    await tester.enterText(find.byType(TextField), 'Indiranagar, Bengaluru');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search studios near "Indiranagar, Bengaluru"'));
    await tester.pumpAndSettle();

    expect(studioSearchBodies.length, 2);
    expect(studioSearchBodies.last.containsKey('location'), isFalse);
    expect(studioSearchBodies.last['latitude'], 12.9784);
    expect(studioSearchBodies.last['longitude'], 77.6408);
    expect(find.text('Indiranagar Studio'), findsOneWidget);
  });

  testWidgets(
      'EnterLocationView uses backend Google Places Autocomplete for any valid typed India location and resolves lat/lng',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorageService();
    await storage.writeString(AppConstants.keyAuthToken, 'jwt-consumer');
    await storage.writeString(AppConstants.keyUserLatitude, '26.9124');
    await storage.writeString(AppConstants.keyUserLongitude, '75.7873');
    await storage.writeString(AppConstants.keyUserLocation, 'Jaipur');

    var denyPlaces = false;
    final studioSearchBodies = <Map<String, dynamic>>[];
    final placesRequests = <({String method, String path, String? auth})>[];
    final dio = Dio()
      ..httpClientAdapter = _HomeMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
        final body = requestBody.isNotEmpty
            ? jsonDecode(requestBody) as Map<String, dynamic>
            : <String, dynamic>{};

        switch (path) {
          case ApiEndpoints.home:
            return _homeJsonEnvelope({
              'currentLocation': 'Jaipur',
              'openStudiosCount': 1,
              'featuredOffer': {'id': 'o1', 'title': 'Offer'},
              'studios': const <Map<String, dynamic>>[],
            });
          case ApiEndpoints.studios:
            if (options.method == 'GET') {
              return _homeJsonEnvelope({
                'id': options.uri.queryParameters['id'],
                'services': const [],
              });
            }
            studioSearchBodies.add(body);
            final lat = (body['latitude'] as num).toDouble();
            return _homeJsonEnvelope([
              {
                'id': lat < 20 ? 'st-koramangala' : 'st-jpr',
                'name': lat < 20 ? 'Koramangala Grooming' : 'Jaipur Studio',
                'address': lat < 20 ? 'Koramangala, Bengaluru' : 'Jaipur',
                'rating': '4.9',
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': '45',
              },
            ]);
          case ApiEndpoints.placesAutocomplete:
            placesRequests.add((
              method: options.method,
              path: path,
              auth: options.headers['Authorization'] as String?,
            ));
            if (denyPlaces) {
              return ResponseBody.fromString(
                jsonEncode({
                  'success': false,
                  'message': 'Places quota exceeded',
                }),
                429,
                headers: {
                  Headers.contentTypeHeader: ['application/json'],
                },
              );
            }
            final query = (body['input'] as String? ?? '').toLowerCase();
            final isIndiranagar = query.contains('indira');
            return _homeJsonEnvelope({
              'input': body['input'],
              'sessionToken': body['sessionToken'],
              'count': 1,
              'suggestions': [
                {
                  'type': 'place',
                  'placeId': isIndiranagar
                      ? 'ChIJ_INDIRANAGAR'
                      : 'ChIJ_KORAMANGALA',
                  'placeResourceName': isIndiranagar
                      ? 'places/ChIJ_INDIRANAGAR'
                      : 'places/ChIJ_KORAMANGALA',
                  'description': isIndiranagar
                      ? 'Indiranagar, Bengaluru, Karnataka, India'
                      : 'Koramangala, Bengaluru, Karnataka, India',
                  'mainText': isIndiranagar ? 'Indiranagar' : 'Koramangala',
                  'secondaryText': 'Bengaluru, Karnataka, India',
                  'distanceMeters': isIndiranagar ? 4200 : 1400,
                },
              ],
            });
          case ApiEndpoints.placesDetails:
            placesRequests.add((
              method: options.method,
              path: path,
              auth: options.headers['Authorization'] as String?,
            ));
            final placeId = options.uri.queryParameters['placeId'] ?? '';
            final isIndiranagar = placeId == 'ChIJ_INDIRANAGAR';
            return _homeJsonEnvelope({
              'placeId': placeId,
              'placeResourceName': 'places/$placeId',
              'formattedAddress': isIndiranagar
                  ? 'Indiranagar, Bengaluru, Karnataka, India'
                  : 'Koramangala, Bengaluru, Karnataka, India',
              'latitude': isIndiranagar ? 12.9784 : 12.9352,
              'longitude': isIndiranagar ? 77.6408 : 77.6245,
              'address': {
                'addressLine1': '',
                'locality': isIndiranagar ? 'Indiranagar' : 'Koramangala',
                'city': 'Bengaluru',
                'state': 'Karnataka',
                'pincode': isIndiranagar ? '560038' : '560034',
                'country': 'India',
                'countryCode': 'IN',
              },
            });
          default:
            return _homeJsonEnvelope(const <String, dynamic>{});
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
          initialRoute: AppRoutes.customerShell,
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

    await tester.tap(find.text('Jaipur'));
    await tester.pumpAndSettle();

    // Default Indian cities load when search box is empty.
    expect(find.text('Bengaluru'), findsOneWidget);

    // Typing triggers debounced backend /places/autocomplete.
    await tester.enterText(find.byType(TextField), 'Koramangala');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Powered by Google'), findsOneWidget);
    expect(find.text('Koramangala'), findsWidgets);
    expect(find.text('Bengaluru, Karnataka, India'), findsOneWidget);
    expect(find.text('1.4 km'), findsOneWidget);

    // Selecting the Google Place resolves its coordinates via /places/details and searches studios by lat/lng.
    await tester.tap(find.text('Koramangala').last);
    await tester.pumpAndSettle();

    expect(find.text('Koramangala Grooming'), findsOneWidget);
    expect(studioSearchBodies.last['action'], 'search');
    expect(studioSearchBodies.last.containsKey('location'), isFalse);
    expect(studioSearchBodies.last['latitude'], 12.9352);
    expect(studioSearchBodies.last['longitude'], 77.6245);
    expect(studioSearchBodies.last['radius'], 10.0);
    expect(
      placesRequests.map((r) => '${r.method} ${r.path}').toList(),
      [
        'POST ${ApiEndpoints.placesAutocomplete}',
        'GET ${ApiEndpoints.placesDetails}',
      ],
    );
    expect(
      placesRequests.every((r) => r.auth == 'Bearer jwt-consumer'),
      isTrue,
    );

    // Selecting a second place from the dropdown updates lat/lng and sends the new coordinates to /studios.
    await tester.tap(find.text('Koramangala'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Indiranagar');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Indiranagar').last);
    await tester.pumpAndSettle();

    expect(studioSearchBodies.last['action'], 'search');
    expect(studioSearchBodies.last.containsKey('location'), isFalse);
    expect(studioSearchBodies.last['latitude'], 12.9784);
    expect(studioSearchBodies.last['longitude'], 77.6408);

    // Re-open when backend Places fails -> surfaces error cleanly without crashing.
    denyPlaces = true;
    await tester.tap(find.text('Indiranagar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bandra');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Places quota exceeded'), findsOneWidget);
    expect(find.text('Search studios near "Bandra"'), findsOneWidget);
  });

  testWidgets(
      'Location change refreshes visibleStudios from PHP map-wrapped /studios, GET /home fallback, and clears stale search text',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorageService();
    await storage.writeString(AppConstants.keyUserLatitude, '26.9124');
    await storage.writeString(AppConstants.keyUserLongitude, '75.7873');
    await storage.writeString(AppConstants.keyUserLocation, 'Jaipur');

    final dio = Dio()
      ..httpClientAdapter = _HomeMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
        final body = requestBody.isNotEmpty
            ? jsonDecode(requestBody) as Map<String, dynamic>
            : <String, dynamic>{};

        switch (path) {
          case ApiEndpoints.home:
            final lat = double.tryParse(
              options.uri.queryParameters['latitude'] ?? '',
            );
            if (lat != null && lat > 35 && lat < 42) {
              return _homeJsonEnvelope({
                'currentLocation': 'SoHo, New York',
                'openStudiosCount': 1,
                'featuredOffer': {'id': 'o1', 'title': 'Offer'},
                'studios': [
                  {
                    'id': 'st-soho-home',
                    'name': 'SoHo Heritage Cuts',
                    'address': '142 Mercer St, SoHo, New York',
                    'rating': '4.9',
                    'is_verified': 1,
                    'is_accepting_bookings': 1,
                    'starting_price': '50',
                  },
                ],
              });
            }
            return _homeJsonEnvelope({
              'currentLocation': 'Jaipur',
              'openStudiosCount': 1,
              'featuredOffer': {'id': 'o1', 'title': 'Offer'},
              'studios': const <Map<String, dynamic>>[],
            });
          case ApiEndpoints.studios:
            final lat = (body['latitude'] as num?)?.toDouble();
            if (lat != null && lat < 30) {
              return _homeJsonEnvelope([
                {
                  'id': 'st-jpr-1',
                  'name': 'Jaipur Classic Salon',
                  'address': 'C-Scheme, Jaipur',
                  'rating': '4.8',
                  'is_verified': 1,
                  'is_accepting_bookings': 1,
                  'starting_price': '40',
                },
              ]);
            }
            if (lat != null && lat < 42) {
              // Empty /studios triggers GET /home studios fallback
              return _homeJsonEnvelope(const <Map<String, dynamic>>[]);
            }
            // Golden Avenue (lat 43.9106): PHP array_filter object response {"1": {...}}
            return _homeJsonEnvelope({
              '1': {
                'id': 'st-gold-1',
                'name': 'Golden Blade Studio',
                'address': 'Golden Avenue',
                'rating': '4.9',
                'categories': '["haircutAndFade","beardRitual"]',
                'amenities': 'AC, WiFi',
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': '55',
              },
            });
          default:
            return _homeJsonEnvelope(const <String, dynamic>{});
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
          initialRoute: AppRoutes.customerShell,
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
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jaipur Classic Salon'), findsOneWidget);

    // Type a studio search query before switching location.
    await tester.enterText(find.byType(TextField), 'Jaipur Classic');
    await tester.pumpAndSettle();

    // Switch to Golden Avenue -> clears stale search and parses PHP keyed map {"1": {...}}.
    await tester.tap(find.text('Jaipur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Golden Avenue'));
    await tester.pumpAndSettle();
    expect(find.text('Golden Blade Studio'), findsOneWidget);
    expect(find.text('Jaipur Classic Salon'), findsNothing);

    // Switch to SoHo, New York -> falls back to GET /home studios when /studios returns [].
    await tester.tap(find.text('Golden Avenue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SoHo, New York'));
    await tester.pumpAndSettle();
    expect(find.text('SoHo Heritage Cuts'), findsOneWidget);
    expect(find.text('Golden Blade Studio'), findsNothing);
  });
  testWidgets(
      'Existing user login clears stale coordinates from another location before loading Home studios',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorageService();
    await storage.writeBool(AppConstants.keyNotificationPermissionGranted, true);
    await storage.writeBool(AppConstants.keyLocationPermissionGranted, true);
    await storage.writeString(AppConstants.keyUserGender, 'Male');
    await storage.writeString(AppConstants.keyUserAge, '26');
    // Simulate stale GPS/previous location coordinates from Bengaluru.
    await storage.writeString(AppConstants.keyUserLocation, 'Bengaluru');
    await storage.writeString(AppConstants.keyUserLatitude, '12.9716');
    await storage.writeString(AppConstants.keyUserLongitude, '77.5946');

    final studioSearchBodies = <Map<String, dynamic>>[];
    final dio = Dio()
      ..httpClientAdapter = _HomeMockDioAdapter((options, requestBody) async {
        final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
        final body = requestBody.isNotEmpty
            ? jsonDecode(requestBody) as Map<String, dynamic>
            : <String, dynamic>{};

        switch (path) {
          case ApiEndpoints.authLogin:
            return _homeJsonEnvelope({
              'token': 'tok-consumer',
              'user': {
                'id': 'u-consumer-jaipur',
                'phoneNumber': '9876543210',
                'role': 'consumer',
                'name': 'Aarav',
                'email': 'consumer@naiyo.app',
                'city': 'Jaipur',
                'gender': 'Male',
                'age': 26,
                'isOnboardingComplete': true,
              },
            });
          case ApiEndpoints.home:
            return _homeJsonEnvelope({
              'currentLocation': 'Jaipur',
              'openStudiosCount': 1,
              'featuredOffer': {'id': 'o1', 'title': 'Offer'},
              'studios': const <Map<String, dynamic>>[],
            });
          case ApiEndpoints.studios:
            if (options.method == 'GET') {
              return _homeJsonEnvelope({
                'id': options.uri.queryParameters['id'],
                'services': const [],
              });
            }
            studioSearchBodies.add(body);
            final lat = (body['latitude'] as num).toDouble();
            final isJaipur = lat > 20;
            return _homeJsonEnvelope([
              {
                'id': isJaipur ? 'st-jaipur' : 'st-blr',
                'name': isJaipur ? 'Jaipur Royal Blade' : 'Bengaluru Fade Lab',
                'address': isJaipur ? 'C-Scheme, Jaipur' : 'Indiranagar, Bengaluru',
                'city': isJaipur ? 'Jaipur' : 'Bengaluru',
                'rating': '4.9',
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': '40',
              },
            ]);
          default:
            return _homeJsonEnvelope(const <String, dynamic>{});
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
          initialRoute: AppRoutes.login,
          getPages: AppPages.routes,
          onInit: () {
            Get.replace<StorageService>(storage);
            Get.replace<PermissionService>(
              DefaultPermissionService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.replace<CurrentLocationService>(
              CurrentLocationService(
                storageService: storage,
                skipPlatformChannel: true,
              ),
            );
            Get.put<ApiClient>(apiClient, permanent: true);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    // Login detects the current device location, replacing stale Bengaluru
    // coordinates and staying separate from the profile city (Jaipur).
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(find.text('Jaipur Royal Blade'), findsWidgets);
    expect(find.text('Bengaluru Fade Lab'), findsNothing);
    expect(studioSearchBodies.length, 1);
    expect(studioSearchBodies.first['latitude'], 40.7233);
    expect(studioSearchBodies.first['longitude'], -74.003);
    expect(storage.readString(AppConstants.keyUserLocation), 'Jaipur');
    expect(
      storage.readString(AppConstants.keyUserCurrentLocation),
      'SoHo, New York',
    );
    expect(storage.readString(AppConstants.keyUserLatitude), '40.7233');
    expect(storage.readString(AppConstants.keyUserLongitude), '-74.003');
  });
}

class _TestGeocodingClient implements geo.Geocoding {
  _TestGeocodingClient(this._addresses);

  final Map<String, List<geo.Location>> _addresses;

  @override
  Future<bool> isPresent() async => true;

  @override
  Future<List<geo.Location>> locationFromAddress(
    String address, {
    dynamic locale,
  }) async => _addresses[address] ?? const [];

  @override
  Future<List<geo.Placemark>> placemarkFromAddress(
    String address, {
    dynamic locale,
  }) async => const [];

  @override
  Future<List<geo.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude, {
    dynamic locale,
  }) async => const [];

  @override
  void setLocaleIdentifier(String localeIdentifier) {}
}

typedef _HomeMockFetchHandler = Future<ResponseBody> Function(
  RequestOptions options,
  String requestBody,
);

final class _HomeMockDioAdapter implements HttpClientAdapter {
  _HomeMockDioAdapter(this._handler);

  final _HomeMockFetchHandler _handler;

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

ResponseBody _homeJsonEnvelope(Object? data) {
  return ResponseBody.fromString(
    jsonEncode({'success': true, 'message': 'OK', 'data': data}),
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}
