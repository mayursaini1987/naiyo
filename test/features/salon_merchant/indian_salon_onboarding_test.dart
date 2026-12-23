import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/dio_api_client.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/indian_business_validators.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/merchant_shop_setup_view.dart';

class _FakeStudioMediaPickerService implements StudioMediaPickerService {
  static final Uint8List _validPng1x1 = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  int _counter = 0;

  @override
  Future<PickedStudioMedia?> pickSingleFromGallery() async {
    _counter++;
    return PickedStudioMedia(
      bytes: _validPng1x1,
      filename: 'single_$_counter.png',
      mimeType: 'image/png',
    );
  }

  @override
  Future<PickedStudioMedia?> pickSingleFromCamera() async {
    _counter++;
    return PickedStudioMedia(
      bytes: _validPng1x1,
      filename: 'camera_$_counter.png',
      mimeType: 'image/png',
    );
  }

  @override
  Future<List<PickedStudioMedia>> pickMultipleFromGallery() async {
    return List.generate(3, (i) {
      _counter++;
      return PickedStudioMedia(
        bytes: _validPng1x1,
        filename: 'slider_${_counter}_$i.png',
        mimeType: 'image/png',
      );
    });
  }
}

typedef _MockAdapterHandler = Future<ResponseBody> Function(
  RequestOptions options,
  String requestBody,
);

final class _MockDioAdapter implements HttpClientAdapter {
  _MockDioAdapter(this._handler);

  final _MockAdapterHandler _handler;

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

void main() {
  tearDown(Get.reset);

  group('IndianBusinessValidators', () {
    test('validates PAN, GSTIN, IFSC, PIN code, phone, Udyam, and Aadhaar mask', () {
      expect(IndianBusinessValidators.validatePan('AAACN4920R'), isNull);
      expect(IndianBusinessValidators.validatePan('INVALID'), isNotNull);

      expect(
        IndianBusinessValidators.validateGst(
          '08AAACN4920R1ZV',
          isGstRegistered: true,
        ),
        isNull,
      );
      expect(
        IndianBusinessValidators.validateGst('', isGstRegistered: false),
        isNull,
      );
      expect(
        IndianBusinessValidators.validateGst('BADGST', isGstRegistered: true),
        isNotNull,
      );

      expect(IndianBusinessValidators.validateIfsc('HDFC0001234'), isNull);
      expect(IndianBusinessValidators.validateIfsc('HDFC1001234'), isNotNull);

      expect(IndianBusinessValidators.validatePincode('302001'), isNull);
      expect(IndianBusinessValidators.validatePincode('002001'), isNotNull);

      expect(
        IndianBusinessValidators.validateIndianPhone('+91 9876543210'),
        isNull,
      );
      expect(
        IndianBusinessValidators.validateIndianPhone('1234567890'),
        isNotNull,
      );

      expect(
        IndianBusinessValidators.validateUdyam('UDYAM-RJ-17-0012345'),
        isNull,
      );
      expect(
        IndianBusinessValidators.validateUdyam('BAD-UDYAM'),
        isNotNull,
      );

      expect(
        IndianBusinessValidators.maskKycId('aadhaar_masked', '123456784321'),
        'XXXX-XXXX-4321',
      );
    });
  });

  group('StudioBannerMedia & API Integration', () {
    test('enforces cover banner, storefront photo, and >=3 slider photos', () {
      const incomplete = StudioBannerMedia(
        primaryBannerUrl: 'https://cdn.naiyo.app/cover.jpg',
        storefrontPhotoUrl: 'https://cdn.naiyo.app/front.jpg',
        sliderImages: [
          StudioSliderImage(imageUrl: 'https://cdn.naiyo.app/1.jpg'),
          StudioSliderImage(imageUrl: 'https://cdn.naiyo.app/2.jpg'),
        ],
      );
      expect(incomplete.hasMandatoryMedia, isFalse);

      const valid = StudioBannerMedia(
        primaryBannerUrl: 'https://cdn.naiyo.app/cover.jpg',
        storefrontPhotoUrl: 'https://cdn.naiyo.app/front.jpg',
        sliderImages: [
          StudioSliderImage(imageUrl: 'https://cdn.naiyo.app/1.jpg'),
          StudioSliderImage(imageUrl: 'https://cdn.naiyo.app/2.jpg'),
          StudioSliderImage(imageUrl: 'https://cdn.naiyo.app/3.jpg'),
        ],
      );
      expect(valid.hasMandatoryMedia, isTrue);
    });

    test('MerchantRegistrationRepositoryImpl uploads media, submits full Indian onboarding, and parses response', () async {
      final storage = InMemoryStorageService();
      Map<String, dynamic>? capturedRegistrationBody;

      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, body) async {
          final parsed = body.trim().isEmpty
              ? <String, dynamic>{}
              : Map<String, dynamic>.from(jsonDecode(body) as Map);
          if (options.path.endsWith(ApiEndpoints.registrationMedia)) {
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'message': 'Uploaded',
                'data': {
                  'mediaUrl':
                      'https://api.naiyo.in/registration/media?file=banner_1.png',
                },
              }),
              201,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          }
          if (options.path.endsWith(ApiEndpoints.registration)) {
            capturedRegistrationBody = parsed;
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'message': 'Submitted',
                'data': {
                  'studio': {
                    'id': 'studio-ind-1',
                    'name': 'Royal Scissors',
                    'address': 'Shop 14, C-Scheme, Jaipur',
                    'city': 'Jaipur',
                    'isVerified': false,
                  },
                  'studioName': 'Royal Scissors',
                  'currentStep': 3,
                  'totalSteps': 4,
                  'estimatedRemaining': '6h remaining',
                  'selectedServices': ['Haircut', 'Beard'],
                  'status': 'under_review',
                  'businessProfile': parsed['businessProfile'],
                  'location': parsed['location'],
                  'media': parsed['media'],
                  'compliance': parsed['compliance'],
                  'banking': {
                    ...?parsed['banking'] as Map<String, dynamic>?,
                    'accountNumberMasked': 'HDFC Bank ••4821',
                    'accountLast4': '4821',
                  },
                  'ownerKyc': {
                    ...?parsed['ownerKyc'] as Map<String, dynamic>?,
                    'kycIdNumberMasked': 'XXXX-XXXX-4321',
                  },
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          }
          return ResponseBody.fromString('Not Found', 404);
        });

      final client = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: dio,
      );
      final repo = MerchantRegistrationRepositoryImpl(apiClient: client);

      final uploadRes = await repo.uploadStudioMedia(
        media: PickedStudioMedia(
          bytes: _FakeStudioMediaPickerService._validPng1x1,
          filename: 'banner.png',
          mimeType: 'image/png',
        ),
        mediaRole: 'slider',
      );
      expect(uploadRes.isSuccess, isTrue);

      final details = StudioOnboardingDetails(
        businessProfile: const StudioBusinessProfile(
          studioName: 'Royal Scissors',
          salonCategory: 'Unisex Studio',
          openingDate: '2023-05-10',
          phoneNumber: '+91 9876543210',
          totalChairs: 4,
        ),
        location: const StudioLocationDetails(
          addressLine1: 'Shop 14, Ahinsa Circle',
          locality: 'C-Scheme',
          city: 'Jaipur',
          state: 'Rajasthan',
          pincode: '302001',
        ),
        media: const StudioBannerMedia(
          primaryBannerUrl: 'https://api.naiyo.in/registration/media?file=c.png',
          storefrontPhotoUrl:
              'https://api.naiyo.in/registration/media?file=f.png',
          sliderImages: [
            StudioSliderImage(
              imageUrl: 'https://api.naiyo.in/registration/media?file=1.png',
            ),
            StudioSliderImage(
              imageUrl: 'https://api.naiyo.in/registration/media?file=2.png',
            ),
            StudioSliderImage(
              imageUrl: 'https://api.naiyo.in/registration/media?file=3.png',
            ),
          ],
        ),
        compliance: const IndianBusinessCompliance(
          entityType: 'sole_proprietorship',
          legalBusinessName: 'Sharma Grooming Co',
          panNumber: 'AAACN4920R',
          isGstRegistered: true,
          gstNumber: '08AAACN4920R1ZV',
          shopActNumber: 'RJ/JPR/2023/441',
          shopActState: 'Rajasthan',
          hygieneSigned: true,
        ),
        banking: const IndianBankSettlementDetails(
          accountHolderName: 'Rohan Sharma',
          accountType: 'current',
          accountNumber: '123456784821',
          bankName: 'HDFC Bank',
          ifscCode: 'HDFC0001234',
        ),
        ownerKyc: const OwnerIdentityKyc(
          signatoryName: 'Rohan Sharma',
          kycIdType: 'aadhaar_masked',
          kycIdNumber: '123456784321',
          ownerSelfieUrl: 'https://api.naiyo.in/registration/media?file=s.png',
        ),
      );

      final submitRes = await repo.submitFullOnboarding(details);
      expect(submitRes.isSuccess, isTrue);
      expect(capturedRegistrationBody?['submitForVerification'], isTrue);
      submitRes.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (status) {
          expect(status.studioName, 'Royal Scissors');
          expect(status.onboardingDetails?.media.hasMandatoryMedia, isTrue);
          expect(
            status.onboardingDetails?.businessProfile.openingDate,
            '2023-05-10',
          );
          expect(status.onboardingDetails?.location.pincode, '302001');
          expect(status.onboardingDetails?.compliance.panNumber, 'AAACN4920R');
          expect(status.onboardingDetails?.banking.ifscCode, 'HDFC0001234');
        },
      );
    });

    test('SalonStudioModel parses Indian studio fields and gallery slider images', () {
      final studio = SalonStudioModel.fromJson({
        'id': 'studio-1',
        'name': 'The Grooming House',
        'salon_category': 'Unisex Studio',
        'rating': '4.6',
        'distance_km': '1.25',
        'opening_date': '2022-04-15',
        'pincode': '302001',
        'total_chairs': 5,
        'available_seats': 3,
        'available_staff': 2,
        'avg_haircut_price': '399.5',
        'opening_time': '09:30 AM',
        'closing_time': '09:30 PM',
        'amenities': ['AC', 'UPI/Card'],
        'gallery_images': [
          'https://cdn.naiyo.in/cover.jpg',
          'https://cdn.naiyo.in/s1.jpg',
          'https://cdn.naiyo.in/s2.jpg',
          'https://cdn.naiyo.in/s3.jpg',
        ],
      });

      expect(studio.salonCategory, 'Unisex Studio');
      expect(studio.rating, 4.6);
      expect(studio.distanceKm, 1.25);
      expect(studio.openingDate, '2022-04-15');
      expect(studio.pincode, '302001');
      expect(studio.totalChairs, 5);
      expect(studio.availableSeats, 3);
      expect(studio.availableStaff, 2);
      expect(studio.avgHaircutPrice, 399);
      expect(studio.galleryImages.length, 4);
      expect(studio.amenities, ['AC', 'UPI/Card']);
    });
  });

  group('MerchantShopSetupView 5-Step Wizard Widget Tests', () {
    testWidgets(
      'enforces mandatory 3 banner slider photos and completes full Indian salon onboarding',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final fakePicker = _FakeStudioMediaPickerService();

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(412, 920),
            minTextAdapt: true,
            splitScreenMode: true,
            fontSizeResolver: FontSizeResolvers.radius,
            builder: (_, _) => GetMaterialApp(
              theme: AppTheme.light,
              initialBinding: InitialBinding(),
              getPages: AppPages.routes,
              home: Builder(
                builder: (ctx) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.put<MerchantRegistrationController>(
                          MerchantRegistrationController(
                            repository: MerchantRegistrationRepositoryImpl(),
                          ),
                        );
                        Get.to<void>(
                          () => MerchantShopSetupView(
                            mediaPickerService: fakePicker,
                          ),
                        );
                      },
                      child: const Text('Open Wizard'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Wizard'));
        await tester.pumpAndSettle();

        expect(find.text('Studio & KYC Setup'), findsOneWidget);

        // Step 1: Business Profile
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Salon / Brand Name *'),
          'Jaipur Royal Cuts',
        );
        // Set opening date via date picker
        await tester.tap(
          find.widgetWithText(TextFormField, 'Salon Opening / Est. Date *'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Salon Contact Phone (+91) *'),
          '+91 9876543210',
        );
        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 2: Location
        expect(find.text('Salon Location & Address'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Shop / Building / Floor No. *'),
          'Shop 14, Ground Floor',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Street / Market / Locality *'),
          'C-Scheme',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'City *'),
          'Jaipur',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, '6-Digit Indian PIN Code *'),
          '302001',
        );
        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 3: Mandatory Banner Slider Photos — should block before uploads!
        expect(find.text('1. Primary Cover Banner *'), findsOneWidget);
        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(
          find.text('Primary cover banner photo is mandatory.'),
          findsOneWidget,
        );

        // Upload Cover Banner
        await tester.ensureVisible(find.text('Upload Cover Banner *'));
        await tester.tap(find.text('Upload Cover Banner *'));
        await tester.pumpAndSettle();

        // Trying to continue without 3 slider photos should block!
        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Please upload at least 3 salon banner slider photos.',
          ),
          findsOneWidget,
        );

        // Add 3 slider photos via multi-pick gallery button
        await tester.ensureVisible(find.text('Add From Gallery'));
        await tester.tap(find.text('Add From Gallery'));
        await tester.pumpAndSettle();

        // Upload Storefront Exterior Photo
        await tester.ensureVisible(find.text('Upload Storefront Photo *'));
        await tester.tap(find.text('Upload Storefront Photo *'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 4: India Tax & Licenses
        expect(find.text('Indian Business Entity & Tax'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Legal Registered Business Name *',
          ),
          'Jaipur Royal Grooming Pvt',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Business / Proprietor PAN *'),
          'AAACN4920R',
        );
        final shopActField = find.widgetWithText(
          TextFormField,
          'Shop & Establishment / Gumasta No. *',
        );
        await tester.ensureVisible(shopActField);
        await tester.enterText(shopActField, 'RJ/JPR/2024/1122');

        final hygieneTile = find.text(
          'Single-Use Blade, Sanitization & Sharp-Waste Pledge *',
        );
        await tester.ensureVisible(hygieneTile);
        await tester.tap(hygieneTile);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Continue'));
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 5: Bank & Owner KYC
        expect(find.text('Indian Bank Settlement Account'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Account Holder / Beneficiary Name *',
          ),
          'Rohan Mehta',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Bank Name *'),
          'HDFC Bank',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Bank Account Number *'),
          '123456784821',
        );
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Confirm Bank Account Number *',
          ),
          '123456784821',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'IFSC Code (11 Characters) *'),
          'HDFC0001234',
        );

        final sigField = find.widgetWithText(
          TextFormField,
          'Authorized Signatory Name *',
        );
        await tester.ensureVisible(sigField);
        await tester.enterText(sigField, 'Rohan Mehta');

        final idField = find.widgetWithText(
          TextFormField,
          'Identity Document Number *',
        );
        await tester.ensureVisible(idField);
        await tester.enterText(idField, '123456784321');

        final uploadButtons = find.text('Upload');
        await tester.ensureVisible(uploadButtons.last);
        await tester.pumpAndSettle();
        // Tap Upload on Owner Live Selfie row
        await tester.tap(uploadButtons.last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Save & Submit for Verification'));
        await tester.tap(find.text('Save & Submit for Verification'));
        await tester.pumpAndSettle();

        final controller = Get.find<MerchantRegistrationController>();
        expect(controller.status.value?.studioName, 'Jaipur Royal Cuts');
        expect(
          controller.status.value?.onboardingDetails?.media.hasMandatoryMedia,
          isTrue,
        );
        expect(
          controller.status.value?.onboardingDetails?.location.pincode,
          '302001',
        );
      },
    );

    testWidgets(
      'Step 2 Search Salon Address auto-fills structured Indian address and GPS from backend Places API',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final storage = InMemoryStorageService();
        await storage.writeString('auth_token', 'jwt-merchant');
        final dio = Dio()
          ..httpClientAdapter = _MockDioAdapter((options, _) async {
            final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
            if (path == ApiEndpoints.placesAutocomplete) {
              return ResponseBody.fromString(
                jsonEncode({
                  'success': true,
                  'message': 'Place predictions fetched',
                  'data': {
                    'suggestions': [
                      {
                        'type': 'place',
                        'placeId': 'ChIJ_CONNAUGHT',
                        'placeResourceName': 'places/ChIJ_CONNAUGHT',
                        'description':
                            'Block B, Connaught Place, New Delhi, Delhi, India',
                        'mainText': 'Block B, Connaught Place',
                        'secondaryText': 'New Delhi, Delhi, India',
                      },
                    ],
                  },
                }),
                200,
                headers: {
                  Headers.contentTypeHeader: ['application/json'],
                },
              );
            }
            if (path == ApiEndpoints.placesDetails) {
              return ResponseBody.fromString(
                jsonEncode({
                  'success': true,
                  'message': 'Place details fetched',
                  'data': {
                    'placeId': 'ChIJ_CONNAUGHT',
                    'placeResourceName': 'places/ChIJ_CONNAUGHT',
                    'formattedAddress':
                        'Block B, Connaught Place, New Delhi, Delhi 110001, India',
                    'latitude': 28.6328,
                    'longitude': 77.2197,
                    'address': {
                      'addressLine1': 'Block B, Inner Circle',
                      'locality': 'Connaught Place',
                      'city': 'New Delhi',
                      'state': 'National Capital Territory of Delhi',
                      'pincode': '110001',
                      'country': 'India',
                      'countryCode': 'IN',
                    },
                  },
                }),
                200,
                headers: {
                  Headers.contentTypeHeader: ['application/json'],
                },
              );
            }
            return ResponseBody.fromString('Not Found', 404);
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
              getPages: AppPages.routes,
              onInit: () {
                Get.put<GooglePlacesService>(
                  GooglePlacesService(apiClient: apiClient),
                  permanent: true,
                );
              },
              home: const MerchantShopSetupView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('2. Location'));
        await tester.pumpAndSettle();

        expect(find.text('Search Salon Address'), findsOneWidget);
        await tester.tap(find.text('Search Salon Address'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Search building, street, locality, or PIN...',
          ),
          'Connaught Place',
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.text('Powered by Google'), findsOneWidget);
        expect(find.text('Block B, Connaught Place'), findsOneWidget);

        await tester.tap(find.text('Block B, Connaught Place'));
        await tester.pumpAndSettle();

        expect(find.text('Pinned GPS: 28.63280, 77.21970'), findsOneWidget);
        expect(
          tester
              .widget<TextFormField>(
                find.widgetWithText(
                  TextFormField,
                  'Shop / Building / Floor No. *',
                ),
              )
              .controller
              ?.text,
          'Block B, Inner Circle',
        );
        expect(
          tester
              .widget<TextFormField>(
                find.widgetWithText(
                  TextFormField,
                  'Street / Market / Locality *',
                ),
              )
              .controller
              ?.text,
          'Connaught Place',
        );
        expect(
          tester
              .widget<TextFormField>(
                find.widgetWithText(TextFormField, 'City *'),
              )
              .controller
              ?.text,
          'New Delhi',
        );
        expect(
          tester
              .widget<TextFormField>(
                find.widgetWithText(
                  TextFormField,
                  '6-Digit Indian PIN Code *',
                ),
              )
              .controller
              ?.text,
          '110001',
        );
        expect(find.text('Delhi'), findsOneWidget);
      },
    );
  });
}
