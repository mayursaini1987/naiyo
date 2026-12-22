import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_config.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/dio_api_client.dart';
import 'package:naiyo/core/network/google_maps_config.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository_impl.dart';
import 'package:naiyo/features/consumer/membership/data/repository/customer_membership_repository_impl.dart';
import 'package:naiyo/features/consumer/profile/data/repository/customer_profile_repository_impl.dart';
import 'package:naiyo/features/consumer/rewards/data/repository/customer_rewards_repository_impl.dart';
import 'package:naiyo/features/consumer/service_session/data/repository/service_session_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/account/data/repository/merchant_account_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/repository/merchant_dashboard_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/insights_period.dart';
import 'package:naiyo/features/salon_merchant/insights/data/repository/merchant_insights_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/registration/data/repository/merchant_registration_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository_impl.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository_impl.dart';
import 'package:naiyo/features/shared/notifications/data/repository/notifications_repository_impl.dart';

typedef _MockFetchHandler = Future<ResponseBody> Function(
  RequestOptions options,
  String requestBody,
);

final class _MockDioAdapter implements HttpClientAdapter {
  _MockDioAdapter(this._handler);

  final _MockFetchHandler _handler;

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

ResponseBody _jsonEnvelope(
  Object? data, {
  int status = 200,
  bool success = true,
  String message = 'OK',
}) {
  return ResponseBody.fromString(
    jsonEncode({'success': success, 'message': message, 'data': data}),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

void main() {
  group('ApiConfig', () {
    test('defaults baseUrl to production Naiyo API endpoint', () {
      expect(
        ApiConfig.defaultBaseUrl,
        'https://naiyyo.sainigirlshosteljbp.site/api',
      );
      expect(ApiConfig.baseUrl, 'https://naiyyo.sainigirlshosteljbp.site/api');
    });
  });

  group('DioApiClient', () {
    test('attaches Bearer token, Content-Type, and query params across GET/POST/PUT', () async {
      final storage = InMemoryStorageService();
      await storage.writeString(AppConstants.keyAuthToken, 'jwt-123');

      late Uri capturedUri;
      late Headers capturedHeaders;
      late String? capturedContentType;
      late String capturedBody;
      late String capturedMethod;

      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, body) async {
          capturedUri = options.uri;
          capturedHeaders = Headers();
          options.headers.forEach((key, value) {
            if (value != null) {
              capturedHeaders.set(key, value);
            }
          });
          capturedContentType = options.contentType;
          capturedBody = body;
          capturedMethod = options.method;
          return _jsonEnvelope({'ok': true});
        });

      final client = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api/',
        dio: dio,
      );

      final getRes = await client.get('studios', queryParameters: {'id': 's1'});
      expect(getRes.isSuccess, isTrue);
      expect(capturedMethod, 'GET');
      expect(
        capturedUri.toString(),
        'http://localhost/naiyo_backend/api/studios?id=s1',
      );
      expect(capturedHeaders.value('Authorization'), 'Bearer jwt-123');
      expect(capturedHeaders.value('Accept'), 'application/json');
      expect(capturedContentType, isNull);

      final postRes = await client.post(
        '/auth/login',
        body: {'email': 'a@b.com'},
      );
      expect(postRes.isSuccess, isTrue);
      expect(capturedMethod, 'POST');
      expect(capturedContentType, 'application/json; charset=UTF-8');
      expect(
        capturedHeaders.value('Content-Type'),
        'application/json; charset=UTF-8',
      );
      expect(jsonDecode(capturedBody), {'email': 'a@b.com'});

      await storage.remove(AppConstants.keyAuthToken);
      final putRes = await client.put('/profile', body: {'name': 'Aarav'});
      expect(putRes.isSuccess, isTrue);
      expect(capturedMethod, 'PUT');
      expect(capturedHeaders.value('Authorization'), isNull);
      expect(capturedContentType, 'application/json; charset=UTF-8');
      expect(
        capturedHeaders.value('Content-Type'),
        'application/json; charset=UTF-8',
      );
      expect(jsonDecode(capturedBody), {'name': 'Aarav'});
    });

    test('maps 400/422 to ValidationFailure and 401/200-false/invalid JSON to ServerFailure', () async {
      final storage = InMemoryStorageService();
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          if (options.uri.path.endsWith('/422')) {
            return _jsonEnvelope(
              null,
              status: 422,
              success: false,
              message: 'Bad input',
            );
          }
          if (options.uri.path.endsWith('/400')) {
            return _jsonEnvelope(
              null,
              status: 400,
              success: false,
              message: 'Missing field',
            );
          }
          if (options.uri.path.endsWith('/401')) {
            return _jsonEnvelope(
              null,
              status: 401,
              success: false,
              message: 'Unauthorized',
            );
          }
          if (options.uri.path.endsWith('/soft-fail')) {
            return _jsonEnvelope(
              null,
              status: 200,
              success: false,
              message: 'Soft failure',
            );
          }
          if (options.uri.path.endsWith('/broken-json-ct')) {
            return ResponseBody.fromString(
              '<html>bad</html>',
              500,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          }
          return ResponseBody.fromString('<html>bad</html>', 500);
        });

      final client = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: dio,
      );

      final r422 = await client.post('/422');
      r422.fold(
        onFailure: (f) {
          expect(f, isA<ValidationFailure>());
          expect(f.message, 'Bad input');
          expect(f.code, '422');
        },
        onSuccess: (_) => fail('Expected failure'),
      );

      final r400 = await client.put('/400');
      r400.fold(
        onFailure: (f) {
          expect(f, isA<ValidationFailure>());
          expect(f.message, 'Missing field');
          expect(f.code, '400');
        },
        onSuccess: (_) => fail('Expected failure'),
      );

      final r401 = await client.get('/401');
      r401.fold(
        onFailure: (f) {
          expect(f, isA<ServerFailure>());
          expect(f.message, 'Unauthorized');
          expect(f.code, '401');
        },
        onSuccess: (_) => fail('Expected failure'),
      );

      final rSoftFail = await client.get('/soft-fail');
      rSoftFail.fold(
        onFailure: (f) {
          expect(f, isA<ServerFailure>());
          expect(f.message, 'Soft failure');
        },
        onSuccess: (_) => fail('Expected failure'),
      );

      final rHtml = await client.get('/broken');
      expect(rHtml.isFailure, isTrue);

      final rBrokenJson = await client.get('/broken-json-ct');
      rBrokenJson.fold(
        onFailure: (f) {
          expect(f, isA<ServerFailure>());
          expect(f.message, 'Invalid server response.');
        },
        onSuccess: (_) => fail('Expected failure'),
      );
    });

    test('maps Dio timeout and connection errors to ServerFailure', () async {
      final storage = InMemoryStorageService();

      final timeoutDio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          throw DioException.receiveTimeout(
            timeout: const Duration(seconds: 15),
            requestOptions: options,
          );
        });
      final timeoutClient = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: timeoutDio,
      );
      final timeoutRes = await timeoutClient.get('/home');
      timeoutRes.fold(
        onFailure: (f) {
          expect(f, isA<ServerFailure>());
          expect(f.message, 'Request timed out. Please try again.');
        },
        onSuccess: (_) => fail('Expected timeout failure'),
      );

      final connDio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'Socket unreachable',
          );
        });
      final connClient = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: connDio,
      );
      final connRes = await connClient.get('/home');
      connRes.fold(
        onFailure: (f) {
          expect(f, isA<ServerFailure>());
          expect(f.message, contains('Network error:'));
        },
        onSuccess: (_) => fail('Expected connection failure'),
      );
    });

    test('logs request and response bodies through Dio LogInterceptor', () async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };
      addTearDown(() => debugPrint = originalDebugPrint);

      final storage = InMemoryStorageService();
      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, _) async {
          return _jsonEnvelope(
            null,
            status: 401,
            success: false,
            message: 'Invalid email or password',
          );
        });

      final client = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: dio,
      );

      final res = await client.post(
        '/auth/login',
        body: {'email': 'test@naiyo.app', 'password': 'password123', 'role': 'consumer'},
      );
      expect(res.isFailure, isTrue);
      expect(dio.interceptors.whereType<LogInterceptor>(), hasLength(1));

      final output = logs.join('\n');
      expect(output, contains('*** Request ***'));
      expect(output, contains('http://localhost/naiyo_backend/api/auth/login'));
      expect(output, contains('test@naiyo.app'));
      expect(output, contains('*** DioException ***'));
      expect(output, contains('Invalid email or password'));
    });
  });

  group('Live repository integrations', () {
    late InMemoryStorageService storage;
    late List<String> calledEndpoints;
    late DioApiClient apiClient;

    setUp(() {
      storage = InMemoryStorageService();
      calledEndpoints = <String>[];

      final dio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, requestBody) async {
          final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
          calledEndpoints.add('${options.method} $path');
          final body = requestBody.isNotEmpty
              ? jsonDecode(requestBody) as Map<String, dynamic>
              : <String, dynamic>{};

          switch (path) {
            case ApiEndpoints.authLogin:
            case ApiEndpoints.authRegister:
            case ApiEndpoints.authVerifyOtp:
            case ApiEndpoints.authSocial:
              if (body['verifyOnly'] == true) {
                return _jsonEnvelope({'verified': true});
              }
              return _jsonEnvelope({
                'token': 'tok-abc',
                'user': {
                  'id': 'u-1',
                  'phoneNumber': '9876543210',
                  'role': body['role'] ?? 'consumer',
                  'name': body['name'] ?? 'Rohan',
                  'email': body['email'] ?? 'rohan@naiyo.com',
                  'city': 'Jaipur',
                  'isOnboardingComplete': true,
                },
              });
            case ApiEndpoints.authSendOtp:
              return _jsonEnvelope({'expiresIn': 600, 'demoCode': '1234'});
            case ApiEndpoints.authResetPassword:
            case ApiEndpoints.authLogout:
              return _jsonEnvelope(null);
            case ApiEndpoints.authCompleteProfile:
              return _jsonEnvelope({
                'id': 'u-1',
                'phoneNumber': '9876543210',
                'role': 'consumer',
                'name': body['name'],
                'email': body['email'],
                'city': body['city'],
                'gender': body['gender'],
                'age': body['age'],
                'profilePhotoUrl': body['profilePhotoUrl'],
                'isOnboardingComplete': true,
              });
            case ApiEndpoints.home:
              final homeQuery = options.uri.queryParameters;
              expect(homeQuery.containsKey('location'), isFalse);
              expect(homeQuery['latitude'], isNotNull);
              expect(homeQuery['longitude'], isNotNull);
              return _jsonEnvelope({
                'currentLocation': 'Jaipur',
                'openStudiosCount': 2,
                'featuredOffer': {
                  'id': 'offer-1',
                  'title': 'Flat 20% off',
                  'subtitle': 'On first booking',
                  'promoCode': 'NAIYO15',
                },
                'studios': [
                  {
                    'id': 'studio-1',
                    'name': 'The Grooming House',
                    'address': 'C-Scheme, Jaipur',
                    'city': 'Jaipur',
                    'rating': '4.80',
                    'review_count': 248,
                    'distance_km': '1.20',
                    'is_verified': 1,
                    'is_accepting_bookings': 1,
                    'starting_price': '40.00',
                  },
                ],
              });
            case ApiEndpoints.homeSuggestions:
              return _jsonEnvelope(['The Grooming House']);
            case ApiEndpoints.studios:
              if (!options.uri.queryParameters.containsKey('id')) {
                if (options.method == 'POST') {
                  expect(body['action'], 'search');
                  expect(body.containsKey('location'), isFalse);
                  expect(body['latitude'], isA<num>());
                  expect(body['longitude'], isA<num>());
                  expect(body['radius'], isA<num>());
                }
                return _jsonEnvelope([
                  {
                    'id': 'studio-1',
                    'name': 'The Grooming House',
                    'address': 'C-Scheme, Jaipur',
                    'city': 'Jaipur',
                    'rating': '4.80',
                    'review_count': 248,
                    'distance_km': '1.20',
                    'is_verified': 1,
                    'is_accepting_bookings': 1,
                    'starting_price': '40.00',
                  },
                ]);
              }
              return _jsonEnvelope({
                'id': 'studio-1',
                'name': 'The Grooming House',
                'is_verified': 1,
                'services': [
                  {
                    'id': 'srv-1',
                    'name': 'Haircut',
                    'category': 'Hair',
                    'duration_minutes': 30,
                    'price': '45.00',
                    'description': 'Precision cut',
                  },
                ],
                'staff': [
                  {
                    'id': 'st-1',
                    'name': 'Julien M.',
                    'role_designation': 'Master Barber',
                    'specialty': 'Fade',
                    'rating': '4.90',
                    'shift_label': '10:00 AM',
                  },
                ],
              });
            case ApiEndpoints.bookings:
              return _jsonEnvelope([
                {
                  'id': 'bk-1',
                  'bookingCode': 'NYO-1001',
                  'customerName': 'Aarav',
                  'serviceId': 'srv-1',
                  'dateTimeLabel': 'Dec 12 - 4:00 PM',
                  'studioId': 'studio-1',
                  'studioName': 'The Grooming House',
                  'address': 'Jaipur',
                  'imageAsset': '',
                  'serviceName': 'Haircut',
                  'barberName': 'Julien M.',
                  'dateLabel': 'Dec 12',
                  'timeSlot': '4:00 PM',
                  'timeLabel': 'Dec 12 - 4:00 PM',
                  'totalAmount': 45,
                  'price': 45,
                  'remindMe': true,
                  'status': 'live',
                  'chairLabel': 'Chair 02',
                  'remainingSeconds': 1200,
                  'totalMinutes': 45,
                },
              ]);
            case ApiEndpoints.bookingsConfirm:
              return _jsonEnvelope({
                'bookingId': 'bk-2',
                'bookingCode': 'NYO-1002',
                'qrPayload': 'NAIYO|bk-2',
                'studioName': 'The Grooming House',
                'serviceName': 'Haircut',
                'dateLabel': body['dateLabel'],
                'timeSlot': body['timeSlot'],
                'barberName': body['barberName'],
                'totalAmount': body['totalAmount'],
              }, status: 201);
            case ApiEndpoints.bookingsRemind:
            case ApiEndpoints.bookingsReschedule:
            case ApiEndpoints.bookingsCancel:
            case ApiEndpoints.bookingsStart:
            case ApiEndpoints.bookingsEnd:
            case ApiEndpoints.bookingsUpdate:
            case ApiEndpoints.bookingsWalkIn:
              return _jsonEnvelope({
                'id': body['bookingId'] ?? 'bk-walk',
                'bookingCode': 'NYO-1001',
                'customerName': body['customerName'] ?? 'Aarav',
                'serviceId': 'srv-1',
                'dateTimeLabel': 'Dec 13 - 5:00 PM',
                'studioId': 'studio-1',
                'studioName': 'The Grooming House',
                'address': 'Jaipur',
                'serviceName': body['serviceName'] ?? 'Haircut',
                'barberName': body['barberName'] ?? 'Julien M.',
                'dateLabel': body['dateLabel'] ?? 'Dec 13',
                'timeSlot': body['timeSlot'] ?? '5:00 PM',
                'timeLabel': 'Dec 13 - 5:00 PM',
                'totalAmount': body['price'] ?? 45,
                'price': body['price'] ?? 45,
                'remindMe': body['remindMe'] ?? false,
                'status': path == ApiEndpoints.bookingsCancel
                    ? 'cancelled'
                    : (path == ApiEndpoints.bookingsEnd
                          ? 'completed'
                          : (path == ApiEndpoints.bookingsStart
                                ? 'live'
                                : 'upcoming')),
                'chairLabel': 'Chair 01',
                'remainingSeconds': 2700,
              });
            case ApiEndpoints.membership:
              return _jsonEnvelope({
                'activePlanId': 'plan-plus',
                'renewalDateLabel': '12 Jan 2027',
                'savedThisMonth': 25,
                'plans': [
                  {
                    'id': 'plan-plus',
                    'name': 'Naiyo Plus',
                    'tagline': 'More savings',
                    'monthlyPrice': 599,
                    'annualPrice': 5999,
                    'perks': ['10% off'],
                    'badge': 'Recommended',
                    'isPopular': true,
                  },
                ],
              });
            case ApiEndpoints.membershipSubscribe:
            case ApiEndpoints.membershipCancel:
              return _jsonEnvelope({'activePlanId': body['planId']});
            case ApiEndpoints.profile:
              return _jsonEnvelope({
                'name': body['name'] ?? 'Aarav',
                'email': body['email'] ?? 'aarav@naiyo.com',
                'phoneNumber': body['phoneNumber'] ?? '9876543210',
                'location': body['location'] ?? 'Jaipur',
                'gender': body['gender'] ?? 'Male',
                'age': body['age'] ?? 26,
                'profilePhotoUrl': body['profilePhotoUrl'],
                'savedPaymentMethod': 'UPI',
                'memberTierLabel': 'Naiyo Plus',
              });
            case ApiEndpoints.profilePhoto:
              return _jsonEnvelope({
                'profilePhotoUrl':
                    'https://cdn.naiyo.app/uploads/profile_u1.png',
              }, status: 201);
            case ApiEndpoints.profilePayment:
              return _jsonEnvelope({'savedPaymentMethod': body['methodLabel']});
            case ApiEndpoints.rewards:
              return _jsonEnvelope({
                'coinsBalance': 240,
                'freeSpinsAvailable': 1,
                'wheelPrizes': ['+50 Coins', 'Hot Towel'],
                'referralCode': 'NAIYO-240',
                'referralTitle': 'Refer & Earn',
                'referralDescription': 'Earn 100 coins',
              });
            case ApiEndpoints.rewardsSpin:
              return _jsonEnvelope({
                'segmentIndex': 0,
                'prizeLabel': '+50 Coins',
                'coinsWon': 50,
                'remainingSpins': 0,
              });
            case ApiEndpoints.serviceSession:
              return _jsonEnvelope({
                'bookingId': 'bk-1',
                'bookingCode': 'NYO-1001',
                'studioName': 'The Grooming House',
                'barberName': 'Julien M.',
                'chairLabel': 'Chair 02',
                'serviceName': 'Haircut',
                'paidAmount': 45,
                'remainingSeconds': 900,
                'totalMinutes': 45,
                'qrPayload': 'NAIYO|NYO-1001|CHAIR_SYNC',
                'isInChair': true,
              });
            case ApiEndpoints.serviceSessionFeedback:
              return _jsonEnvelope({
                'bookingId': body['bookingId'],
                'rating': body['rating'],
                'coinsEarned': 25,
                'comment': body['comment'],
              });
            case ApiEndpoints.notifications:
              return _jsonEnvelope([
                {
                  'id': 'n1',
                  'title': 'Live Chair',
                  'message': 'Chair 02 ready',
                  'timeAgo': '2m ago',
                  'type': 'chairSync',
                  'role': 'consumer',
                  'isRead': false,
                },
              ]);
            case ApiEndpoints.notificationsMarkRead:
            case ApiEndpoints.notificationsMarkAllRead:
              return _jsonEnvelope(null);
            case ApiEndpoints.merchantAccount:
            case ApiEndpoints.merchantAccountBank:
            case ApiEndpoints.merchantAccountWithdraw:
              return _jsonEnvelope({
                'id': 'merchant-1',
                'merchantName': body['merchantName'] ?? 'Rohan',
                'phoneNumber': body['phoneNumber'] ?? '9876543211',
                'gender': body['gender'] ?? 'Male',
                'age': body['age'] ?? 31,
                'profilePhotoUrl': body['profilePhotoUrl'],
                'balance': 12000.0,
                'coinsBalance': 480,
                'bankAccountMask': body['bankAccountMask'] ?? '**** 4821',
                'payoutHistory': [
                  {
                    'id': 'p1',
                    'amount': 450.5,
                    'bankAccountMask': '**** 4821',
                    'dateLabel': '12 Dec 2026',
                    'statusLabel': 'Pending',
                  },
                ],
              });
            case ApiEndpoints.dashboard:
              return _jsonEnvelope({
                'studioName': 'The Grooming House',
                'isVerified': true,
                'isAcceptingBookings': true,
                'activeChairsCount': 1,
                'nextSlot': 'Today, 12:30 PM',
                'staff': [
                  {
                    'id': 'st-1',
                    'name': 'Julien',
                    'roleDesignation': 'Master Barber',
                    'isOnFloor': true,
                  },
                ],
                'activeServicesCount': 4,
                'serviceScorePercent': 92,
                'averageRating': 4.8,
                'reviewCount': 248,
                'isVerificationDone': true,
                'verificationSubtitle': 'Verified',
                'hasUnreadNotifications': false,
                'merchantInitial': 'T',
              });
            case ApiEndpoints.dashboardToggle:
              return _jsonEnvelope({
                'isAcceptingBookings': body['isAcceptingBookings'],
              });
            case ApiEndpoints.staff:
            case ApiEndpoints.staffToggle:
              return options.method == 'GET'
                  ? _jsonEnvelope([
                      {
                        'id': 'st-1',
                        'name': 'Julien M.',
                        'roleDesignation': 'Master Barber',
                        'specialty': 'Fade',
                        'experienceYears': 5,
                        'rating': 4.9,
                        'shiftLabel': '10-7',
                        'isOnFloor': true,
                        'isIdVerified': true,
                        'isSelfieVerified': true,
                      },
                    ])
                  : _jsonEnvelope({
                      'id': body['id'] ?? body['staffId'] ?? 'st-2',
                      'name': body['name'] ?? 'Julien M.',
                      'roleDesignation':
                          body['roleDesignation'] ?? 'Master Barber',
                      'specialty': body['specialty'] ?? 'Fade',
                      'experienceYears': 5,
                      'rating': 4.8,
                      'shiftLabel': '10-7',
                      'isOnFloor': false,
                      'isIdVerified': true,
                      'isSelfieVerified': true,
                    });
            case ApiEndpoints.staffDelete:
            case ApiEndpoints.servicesDelete:
              return _jsonEnvelope(null);
            case ApiEndpoints.services:
            case ApiEndpoints.servicesToggle:
              return options.method == 'GET'
                  ? _jsonEnvelope([
                      {
                        'id': 'srv-1',
                        'name': 'Haircut',
                        'category': 'Hair',
                        'durationMinutes': 30,
                        'price': 45,
                        'description': 'Clean cut',
                        'isActive': true,
                      },
                    ])
                  : _jsonEnvelope({
                      'id': body['serviceId'] ?? body['id'] ?? 'srv-2',
                      'name': body['name'] ?? 'Haircut',
                      'category': body['category'] ?? 'Hair',
                      'durationMinutes': 30,
                      'price': body['price'] ?? 45,
                      'description': 'Clean cut',
                      'isActive': false,
                    });
            case ApiEndpoints.insights:
              return _jsonEnvelope({
                'period': 'weekly',
                'totalBookings': 14,
                'revenue': 630,
                'rankingBadge': 'Top 5%',
                'revenueLabel': 'Weekly Revenue',
                'formattedRevenue': '\$630',
                'revenueDelta': '+14%',
                'completedCuts': 14,
                'onTimeSyncText': '98% on-time',
                'chartTitle': 'Daily Bookings',
                'dateRangeLabel': 'Last 7 days',
                'bars': [
                  {'label': 'M', 'value': 2, 'highlight': 'peak'},
                ],
                'membershipTitle': 'Boost',
                'membershipDescription': 'Grow',
                'adsTitle': 'Ads',
                'adsSubtitle': 'Local',
              });
            case ApiEndpoints.registration:
              return _jsonEnvelope({
                'studio': {
                  'id': 'studio-1',
                  'name': body['studioName'] ?? 'The Grooming House',
                  'address': 'C-Scheme',
                  'city': 'Jaipur',
                  'isVerified': true,
                },
                'studioName': body['studioName'] ?? 'The Grooming House',
                'currentStep': 4,
                'totalSteps': 4,
                'estimatedRemaining': 'Verified & Live',
                'selectedServices': ['Haircut'],
                'status': 'verified',
              });
            case ApiEndpoints.registrationServices:
              return _jsonEnvelope({'selectedServices': body['services']});
            default:
              return _jsonEnvelope(
                null,
                status: 404,
                success: false,
                message: 'Not found',
              );
          }
        });

      apiClient = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: dio,
      );
    });

    test(
      'AuthRepositoryImpl hits all auth endpoints and maps merchant role',
      () async {
        final repo = AuthRepositoryImpl(
          storageService: storage,
          permissionService: DefaultPermissionService(),
          apiClient: apiClient,
        );

        final login = await repo.signInWithEmail(
          email: 'merchant@naiyo.com',
          password: 'password',
          role: UserRole.merchant,
        );
        expect(login.isSuccess, isTrue);
        login.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (u) => expect(u.role, UserRole.merchant),
        );
        expect(storage.readString(AppConstants.keyAuthToken), 'tok-abc');
        expect(storage.readString(AppConstants.keyUserRole), 'merchant');

        final emailOtp = await repo.sendEmailVerificationCode(email: 'a@b.com');
        expect(emailOtp.isSuccess, isTrue);
        emailOtp.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (code) => expect(code, '1234'),
        );
        expect(
          (await repo.verifyEmailCode(
            email: 'a@b.com',
            code: '1234',
          )).isSuccess,
          isTrue,
        );
        expect(
          (await repo.resetPassword(
            email: 'a@b.com',
            newPassword: 'secret1',
          )).isSuccess,
          isTrue,
        );
        final phoneOtp = await repo.sendOtp(phoneNumber: '9876543210');
        expect(phoneOtp.isSuccess, isTrue);
        phoneOtp.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (code) => expect(code, '1234'),
        );
        expect(
          (await repo.verifyOtp(
            phoneNumber: '9876543210',
            otp: '1234',
            role: UserRole.consumer,
          )).isSuccess,
          isTrue,
        );
        expect(
          (await repo.completeProfile(
            name: 'Aarav',
            email: 'a@b.com',
            city: 'Jaipur',
            gender: 'Male',
            age: 25,
          )).isSuccess,
          isTrue,
        );
        expect(
          (await repo.signInWithSocial(
            provider: 'google',
            role: UserRole.consumer,
          )).isSuccess,
          isTrue,
        );
        expect((await repo.signOut()).isSuccess, isTrue);
        expect(storage.readString(AppConstants.keyAuthToken), isNull);
      },
    );

    test('Consumer repositories parse PHP payloads including decimal strings and 0/1 flags', () async {
      final locationService = CurrentLocationService(storageService: storage);
      final homeRepoWithoutCoords = CustomerHomeRepositoryImpl(
        apiClient: apiClient,
      );
      expect(
        (await homeRepoWithoutCoords.getHomeFeed(location: 'Jaipur')).isFailure,
        isTrue,
      );
      expect(
        (await homeRepoWithoutCoords.getStudios(location: 'Jaipur')).isFailure,
        isTrue,
      );
      expect(calledEndpoints, isEmpty);

      await locationService.rememberCoordinates(
        const LocationCoordinates(latitude: 26.9124, longitude: 75.7873),
      );
      final homeRepo = CustomerHomeRepositoryImpl(
        apiClient: apiClient,
        locationService: locationService,
      );
      final feed = await homeRepo.getHomeFeed(location: 'Jaipur');
      feed.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (data) {
          expect(data.studios.length, 1);
          expect(data.studios.first.rating, 4.8);
          expect(data.studios.first.isVerified, isTrue);
          expect(data.studios.first.startingPrice, 40);
        },
      );
      final explicitFeed = await homeRepoWithoutCoords.getHomeFeed(
        latitude: 26.9124,
        longitude: 75.7873,
      );
      explicitFeed.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (data) => expect(data.studios.length, 1),
      );
      final studiosList = await homeRepo.getStudios();
      studiosList.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (studios) => expect(studios.single.id, 'studio-1'),
      );
      final studioDetails = await homeRepo.getStudioDetails('studio-1');
      studioDetails.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (details) {
          expect(details.services.single.name, 'Haircut');
          expect(details.barbers.single.name, 'Julien M.');
          expect(details.barbers.single.roleDesignation, 'Master Barber');
        },
      );
      expect(
        (await homeRepo.getSearchSuggestions('Grooming')).isSuccess,
        isTrue,
      );

      final bookingRepo = CustomerBookingRepositoryImpl(apiClient: apiClient);
      final resolvedOptions = await bookingRepo.getBookingOptions(studioId: '');
      resolvedOptions.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (opts) => expect(opts.services.single.price, 45.0),
      );
      final options = await bookingRepo.getBookingOptions(studioId: 'studio-1');
      options.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (opts) {
          expect(opts.services.single.price, 45.0);
          expect(opts.barbers.single.name, 'Julien M.');
          expect(opts.barbers.single.roleDesignation, 'Master Barber');
        },
      );
      expect(
        (await bookingRepo.confirmBooking(
          studioId: 'studio-1',
          studioName: 'The Grooming House',
          serviceId: 'srv-1',
          serviceName: 'Haircut',
          dateLabel: 'Dec 12',
          timeSlot: '4:00 PM',
          barberId: 'st-1',
          barberName: 'Julien M.',
          totalAmount: 45,
        )).isSuccess,
        isTrue,
      );
      final list = await bookingRepo.getCustomerBookings();
      list.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (items) =>
            expect(items.single.status, CustomerBookingStatus.upcoming),
      );
      expect(
        (await bookingRepo.toggleRemindMe(
          bookingId: 'bk-1',
          remindMe: false,
        )).isSuccess,
        isTrue,
      );
      expect(
        (await bookingRepo.rescheduleBooking(
          bookingId: 'bk-1',
          dateLabel: 'Dec 13',
          timeSlot: '5:00 PM',
        )).isSuccess,
        isTrue,
      );
      expect((await bookingRepo.cancelBooking('bk-1')).isSuccess, isTrue);

      final membershipRepo = CustomerMembershipRepositoryImpl(
        apiClient: apiClient,
      );
      expect((await membershipRepo.getMembershipOverview()).isSuccess, isTrue);
      expect(
        (await membershipRepo.subscribeToPlan('plan-plus')).isSuccess,
        isTrue,
      );
      expect((await membershipRepo.cancelMembership()).isSuccess, isTrue);

      final profileRepo = CustomerProfileRepositoryImpl(
        storage,
        apiClient: apiClient,
      );
      expect((await profileRepo.getProfile()).isSuccess, isTrue);
      final updatedProfileResult = await profileRepo.updateProfile(
        name: 'Aarav',
        email: 'a@b.com',
        phoneNumber: '999',
        location: 'Jaipur',
        gender: 'Male',
        age: 25,
        profilePhoto: PickedProfilePhoto(
          bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
          filename: 'photo.png',
          mimeType: 'image/png',
        ),
      );
      expect(updatedProfileResult.isSuccess, isTrue);
      updatedProfileResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (p) {
          expect(p.gender, 'Male');
          expect(p.age, 25);
          expect(
            p.profilePhotoUrl,
            'https://cdn.naiyo.app/uploads/profile_u1.png',
          );
        },
      );
      expect((await profileRepo.updatePaymentMethod('Card')).isSuccess, isTrue);

      final rewardsRepo = CustomerRewardsRepositoryImpl(apiClient: apiClient);
      expect((await rewardsRepo.getRewardSummary()).isSuccess, isTrue);
      expect((await rewardsRepo.spinWheel()).isSuccess, isTrue);

      final sessionRepo = ServiceSessionRepositoryImpl(apiClient: apiClient);
      expect((await sessionRepo.getActiveSession()).isSuccess, isTrue);
      expect(
        (await sessionRepo.submitFeedback(
          bookingId: 'bk-1',
          rating: 5,
        )).isSuccess,
        isTrue,
      );

      final notifRepo = NotificationsRepositoryImpl(apiClient: apiClient);
      expect(
        (await notifRepo.getNotifications(UserRole.consumer)).isSuccess,
        isTrue,
      );
      expect((await notifRepo.markAsRead('n1')).isSuccess, isTrue);
      expect(
        (await notifRepo.markAllAsRead(UserRole.consumer)).isSuccess,
        isTrue,
      );
    });

    test('Merchant repositories execute all dashboard, bookings, staff/services, insights, registration, and account endpoints', () async {
      final dashRepo = MerchantDashboardRepositoryImpl(apiClient: apiClient);
      final dashResult = await dashRepo.getDashboard();
      expect(dashResult.isSuccess, isTrue);
      dashResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dash) =>
            expect(dash.staff.single.roleDesignation, 'Master Barber'),
      );
      expect(
        (await dashRepo.toggleStudioAvailability(false)).isSuccess,
        isTrue,
      );
      expect((await dashRepo.toggleStaffFloorStatus('st-1')).isSuccess, isTrue);

      final merchantBookRepo = MerchantBookingsRepositoryImpl(apiClient: apiClient);
      final bookings = await merchantBookRepo.getBookings();
      bookings.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (items) =>
            expect(items.single.status, MerchantBookingStatus.live),
      );
      expect((await merchantBookRepo.startSessionByQr('bk-1')).isSuccess, isTrue);
      expect((await merchantBookRepo.endSessionByQr('bk-1')).isSuccess, isTrue);
      expect(
        (await merchantBookRepo.updateHistoryBooking(
          bookingId: 'bk-1',
          serviceName: 'Cut',
          barberName: 'Julien',
          price: 50,
        )).isSuccess,
        isTrue,
      );
      expect(
        (await merchantBookRepo.createWalkInBooking(
          customerName: 'Walkin',
          serviceName: 'Cut',
          barberName: 'Julien',
          price: 35,
          totalMinutes: 30,
        )).isSuccess,
        isTrue,
      );
      expect(
        (await merchantBookRepo.cancelBooking(
          bookingId: 'bk-1',
          reason: 'Busy',
        )).isSuccess,
        isTrue,
      );

      final staffRepo = MerchantStaffServicesRepositoryImpl(apiClient: apiClient);
      final staffList = await staffRepo.getStaff();
      expect(staffList.isSuccess, isTrue);
      staffList.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (items) =>
            expect(items.single.roleDesignation, 'Master Barber'),
      );
      final addedStaff = await staffRepo.addStaff(
        name: 'Sam',
        roleDesignation: 'Senior Barber',
        specialty: 'Cut',
        experienceYears: 3,
        shiftLabel: '10-6',
        isIdVerified: true,
        isSelfieVerified: true,
      );
      expect(addedStaff.isSuccess, isTrue);
      addedStaff.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (member) =>
            expect(member.roleDesignation, 'Senior Barber'),
      );
      final updatedStaff = await staffRepo.addStaff(
        id: 'st-1',
        name: 'Sam',
        roleDesignation: 'Salon Manager',
        specialty: 'Cut',
        experienceYears: 4,
        shiftLabel: '10-6',
        isIdVerified: true,
        isSelfieVerified: true,
      );
      expect(updatedStaff.isSuccess, isTrue);
      updatedStaff.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (member) {
          expect(member.id, 'st-1');
          expect(member.roleDesignation, 'Salon Manager');
        },
      );
      expect((await staffRepo.toggleStaffFloor('st-1')).isSuccess, isTrue);
      expect((await staffRepo.removeStaff('st-1')).isSuccess, isTrue);
      expect((await staffRepo.getServices()).isSuccess, isTrue);
      expect(
        (await staffRepo.upsertService(
          name: 'Beard',
          category: 'Beard',
          durationMinutes: 25,
          price: 30,
          description: 'Trim',
        )).isSuccess,
        isTrue,
      );
      expect((await staffRepo.toggleServiceActive('srv-1')).isSuccess, isTrue);
      expect((await staffRepo.removeService('srv-1')).isSuccess, isTrue);

      final insightsRepo = MerchantInsightsRepositoryImpl(apiClient: apiClient);
      expect(
        (await insightsRepo.getInsights(InsightsPeriod.weekly)).isSuccess,
        isTrue,
      );

      final regRepo = MerchantRegistrationRepositoryImpl(apiClient: apiClient);
      expect((await regRepo.getVerificationStatus()).isSuccess, isTrue);
      expect(
        (await regRepo.updateSelectedServices(['Haircut'])).isSuccess,
        isTrue,
      );
      expect(
        (await regRepo.submitShopSetup(
          studioName: 'The Grooming House',
          address: 'Jaipur',
          phoneNumber: '987',
          gstNumber: 'GST',
          panNumber: 'PAN',
          bankAccountMask: '4821',
          photosUploaded: true,
          hygieneSigned: true,
        )).isSuccess,
        isTrue,
      );

      final accRepo = MerchantAccountRepositoryImpl(
        apiClient: apiClient,
        storageService: storage,
      );
      expect((await accRepo.getAccount()).isSuccess, isTrue);
      expect(
        (await accRepo.updateProfile(
          merchantName: 'Rohan',
          phoneNumber: '987',
          gender: 'Male',
          age: 30,
        )).isSuccess,
        isTrue,
      );
      expect((await accRepo.updateBankAccount('HDFC 4821')).isSuccess, isTrue);
      expect((await accRepo.withdrawBalance(200)).isSuccess, isTrue);
      expect((await accRepo.getPayoutHistory()).isSuccess, isTrue);
      await storage.writeString(AppConstants.keyAuthToken, 'merchant-tok');
      expect((await accRepo.signOut()).isSuccess, isTrue);
      expect(
        calledEndpoints.contains('POST ${ApiEndpoints.authLogout}'),
        isTrue,
      );
      expect(storage.readString(AppConstants.keyAuthToken), isNull);
    });

    test('CustomerHomeRepositoryImpl searches studios strictly by latitude and longitude', () async {
      final recordedRequests = <({String method, String path, Map<String, String> query, Map<String, dynamic> body})>[];
      var failHomeEndpoint = false;
      var failStudiosEndpoint = false;

      final strictDio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, requestBody) async {
          final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
          final body = requestBody.isNotEmpty
              ? jsonDecode(requestBody) as Map<String, dynamic>
              : <String, dynamic>{};
          recordedRequests.add((
            method: options.method,
            path: path,
            query: options.uri.queryParameters,
            body: body,
          ));

          if (path == ApiEndpoints.home) {
            if (failHomeEndpoint) {
              return _jsonEnvelope(
                null,
                status: 400,
                success: false,
                message: 'Home error',
              );
            }
            return _jsonEnvelope({
              'currentLocation': 'Fallback City',
              'openStudiosCount': 99,
              'featuredOffer': {'id': 'o1', 'title': 'Offer'},
              'studios': [
                {
                  'id': 'leaked-home-studio',
                  'name': 'Should Never Leak',
                },
              ],
            });
          }
          if (path == ApiEndpoints.studios) {
            if (failStudiosEndpoint) {
              return _jsonEnvelope(
                null,
                status: 500,
                success: false,
                message: 'Studios search failed',
              );
            }
            return _jsonEnvelope([
              {
                'id': 'studio-latlng',
                'name': 'LatLng Grooming Lounge',
                'address': 'Malviya Nagar, Jaipur',
                'city': 'Jaipur',
                'rating': '4.9',
                'is_verified': 1,
                'is_accepting_bookings': 1,
                'starting_price': '45',
              },
            ]);
          }
          return _jsonEnvelope(null, status: 404, success: false);
        });

      final strictApi = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: strictDio,
      );
      final fakeGeocoding = _FakeGeocodingClient({
        'Malviya Nagar, Jaipur': const [
          geo.Location(latitude: 26.8505, longitude: 75.8058),
        ],
      });
      final locationService = CurrentLocationService(
        storageService: storage,
        geocodingClient: fakeGeocoding,
      );
      final repo = CustomerHomeRepositoryImpl(
        apiClient: strictApi,
        locationService: locationService,
      );

      // searchLocations must not trigger an unlocated /studios search.
      final suggestions = await repo.searchLocations('');
      expect(suggestions.isSuccess, isTrue);
      expect(recordedRequests, isEmpty);

      // Unknown un-geocodable location refuses to search without lat/lng.
      final missingCoords = await repo.getHomeFeed(location: 'Unknown Place XYZ');
      missingCoords.fold(
        onFailure: (f) => expect(f, isA<ValidationFailure>()),
        onSuccess: (_) => fail('Expected ValidationFailure without coordinates'),
      );
      expect(recordedRequests, isEmpty);

      // Geocodable address resolves lat/lng and searches ONLY using latitude & longitude.
      final feedResult = await repo.getHomeFeed(
        location: 'Malviya Nagar, Jaipur',
        radiusKm: 25,
      );
      feedResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (feed) {
          expect(feed.currentLocation, 'Malviya Nagar, Jaipur');
          expect(feed.studios.single.id, 'studio-latlng');
          expect(feed.openStudiosCount, 1);
        },
      );
      final studiosReq = recordedRequests.firstWhere(
        (r) => r.path == ApiEndpoints.studios,
      );
      expect(studiosReq.body['action'], 'search');
      expect(studiosReq.body['latitude'], 26.8505);
      expect(studiosReq.body['longitude'], 75.8058);
      expect(studiosReq.body['radius'], 25.0);
      expect(studiosReq.body.containsKey('location'), isFalse);

      final homeReq = recordedRequests.firstWhere(
        (r) => r.path == ApiEndpoints.home,
      );
      expect(homeReq.query['latitude'], '26.8505');
      expect(homeReq.query['longitude'], '75.8058');
      expect(homeReq.query.containsKey('location'), isFalse);

      // Even if GET /home fails, POST /studios lat/lng results still load Home.
      failHomeEndpoint = true;
      final resilientFeed = await repo.getHomeFeed(
        location: 'Malviya Nagar, Jaipur',
      );
      resilientFeed.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (feed) => expect(feed.studios.single.id, 'studio-latlng'),
      );

      // If POST /studios fails, GET /home studios are never leaked.
      failHomeEndpoint = false;
      failStudiosEndpoint = true;
      final failedFeed = await repo.getHomeFeed(
        location: 'Malviya Nagar, Jaipur',
      );
      expect(failedFeed.isFailure, isTrue);
    });

    test('GooglePlacesService calls authenticated backend /places/autocomplete and /places/details with session tokens', () async {
      final placesCalls = <({String method, String path, Map<String, dynamic> headers, Map<String, String> query, Map<String, dynamic> body})>[];
      var failPlacesMode = false;

      await storage.writeString(AppConstants.keyAuthToken, 'jwt-places-token');

      final placesDio = Dio()
        ..httpClientAdapter = _MockDioAdapter((options, requestBody) async {
          final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
          final body = requestBody.isNotEmpty
              ? jsonDecode(requestBody) as Map<String, dynamic>
              : <String, dynamic>{};
          placesCalls.add((
            method: options.method,
            path: path,
            headers: Map<String, dynamic>.from(options.headers),
            query: options.uri.queryParameters,
            body: body,
          ));

          if (failPlacesMode) {
            return _jsonEnvelope(
              null,
              status: 503,
              success: false,
              message: 'Location search service is not configured',
            );
          }

          if (path == ApiEndpoints.placesAutocomplete) {
            return _jsonEnvelope({
              'input': body['input'],
              'sessionToken': body['sessionToken'],
              'count': 1,
              'suggestions': [
                {
                  'type': 'place',
                  'placeId': 'ChIJ_C_SCHEME',
                  'placeResourceName': 'places/ChIJ_C_SCHEME',
                  'description': 'C-Scheme, Jaipur, Rajasthan, India',
                  'mainText': 'C-Scheme',
                  'secondaryText': 'Jaipur, Rajasthan, India',
                  'types': ['sublocality_level_1', 'sublocality'],
                  'distanceMeters': 1450,
                },
              ],
            }, message: 'Place predictions fetched');
          }

          if (path == ApiEndpoints.placesDetails) {
            return _jsonEnvelope({
              'placeId': options.uri.queryParameters['placeId'],
              'placeResourceName':
                  'places/${options.uri.queryParameters['placeId']}',
              'formattedAddress':
                  'Ahinsa Circle, C-Scheme, Jaipur, Rajasthan 302001, India',
              'shortFormattedAddress': 'C-Scheme, Jaipur, Rajasthan',
              'latitude': 26.9048,
              'longitude': 75.7995,
              'address': {
                'addressLine1': 'Ahinsa Circle, Ashok Marg',
                'locality': 'C-Scheme',
                'city': 'Jaipur',
                'state': 'Rajasthan',
                'pincode': '302001',
                'postalCode': '302001',
                'country': 'India',
                'countryCode': 'IN',
              },
              'viewport': {
                'low': {'latitude': 26.899, 'longitude': 75.791},
                'high': {'latitude': 26.911, 'longitude': 75.808},
              },
              if (options.uri.queryParameters['includeDisplayName'] == 'true')
                'displayName': 'C-Scheme',
            }, message: 'Place details fetched');
          }

          return _jsonEnvelope(null, status: 404, success: false);
        });

      expect(GoogleMapsConfig.defaultRegionCode, 'in');
      expect(GoogleMapsConfig.defaultAutocompleteRadiusMeters, 50000.0);

      final placesApiClient = DioApiClient(
        storageService: storage,
        baseUrl: 'http://localhost/naiyo_backend/api',
        dio: placesDio,
      );
      final service = GooglePlacesService(apiClient: placesApiClient);

      // Queries < 2 characters do not call backend /places/autocomplete.
      expect(await service.autocomplete('C'), isEmpty);
      expect(placesCalls, isEmpty);

      // POST /places/autocomplete sends Bearer token, India region restriction, sessionToken, locationBias, and origin.
      final predictions = await service.autocomplete(
        'C-Scheme',
        biasCoordinates: const LocationCoordinates(
          latitude: 26.9124,
          longitude: 75.7873,
        ),
        radiusMeters: 90000, // clamped to backend max 50000
      );
      expect(predictions.single.title, 'C-Scheme');
      expect(predictions.single.address, 'Jaipur, Rajasthan, India');
      expect(predictions.single.placeId, 'ChIJ_C_SCHEME');
      expect(predictions.single.placeResourceName, 'places/ChIJ_C_SCHEME');
      expect(predictions.single.distanceMeters, 1450);
      expect(predictions.single.types, ['sublocality_level_1', 'sublocality']);
      expect(predictions.single.isGooglePlace, isTrue);

      final autoCall = placesCalls.single;
      expect(autoCall.method, 'POST');
      expect(autoCall.path, ApiEndpoints.placesAutocomplete);
      expect(autoCall.headers['Authorization'], 'Bearer jwt-places-token');
      expect(autoCall.body['input'], 'C-Scheme');
      expect(autoCall.body['regionCode'], 'IN');
      expect(autoCall.body['includedRegionCodes'], ['in']);
      expect(
        ((autoCall.body['locationBias'] as Map)['circle'] as Map)['radius'],
        50000.0,
      );
      expect(autoCall.body['origin'], {'latitude': 26.9124, 'longitude': 75.7873});
      final sessionToken = autoCall.body['sessionToken'] as String;
      expect(sessionToken, isNotEmpty);

      // GET /places/details consumes the same sessionToken and returns structured address & coordinates.
      final details = await service.fetchPlaceDetails(
        'places/ChIJ_C_SCHEME',
        includeDisplayName: true,
      );
      expect(details.placeId, 'ChIJ_C_SCHEME');
      expect(
        details.coordinates,
        const LocationCoordinates(latitude: 26.9048, longitude: 75.7995),
      );
      expect(details.address.addressLine1, 'Ahinsa Circle, Ashok Marg');
      expect(details.address.locality, 'C-Scheme');
      expect(details.address.city, 'Jaipur');
      expect(details.address.state, 'Rajasthan');
      expect(details.address.pincode, '302001');
      expect(details.address.countryCode, 'IN');
      expect(details.viewport?.low.latitude, 26.899);
      expect(details.displayName, 'C-Scheme');

      final detailsCall = placesCalls.last;
      expect(detailsCall.method, 'GET');
      expect(detailsCall.path, ApiEndpoints.placesDetails);
      expect(detailsCall.headers['Authorization'], 'Bearer jwt-places-token');
      expect(detailsCall.query['placeId'], 'ChIJ_C_SCHEME');
      expect(detailsCall.query['sessionToken'], sessionToken);
      expect(detailsCall.query['regionCode'], 'IN');
      expect(detailsCall.query['includeDisplayName'], 'true');

      // Subsequent details call without autocomplete does not reuse the consumed sessionToken.
      final coords = await service.fetchPlaceCoordinates('ChIJ_C_SCHEME');
      expect(
        coords,
        const LocationCoordinates(latitude: 26.9048, longitude: 75.7995),
      );
      expect(placesCalls.last.query.containsKey('sessionToken'), isFalse);

      // Backend failures throw GooglePlacesException with status code and message.
      failPlacesMode = true;
      await expectLater(
        () => service.autocomplete('Jaipur'),
        throwsA(
          isA<GooglePlacesException>()
              .having((e) => e.code, 'code', '503')
              .having(
                (e) => e.message,
                'message',
                'Location search service is not configured',
              ),
        ),
      );
    });

    test(
      'CustomerHomeRepositoryImpl parses PHP map-wrapped /studios, /home fallback, and location-search fallback',
      () async {
        final storage = InMemoryStorageService();
        final locationService = CurrentLocationService(
          storageService: storage,
          skipPlatformChannel: true,
        );
        await locationService.rememberLocation('Jaipur');
        await locationService.rememberCoordinates(
          const LocationCoordinates(latitude: 26.9124, longitude: 75.7873),
        );

        expect(
          extractApiMapList({
            'success': true,
            'data': {
              'studios': [
                {'id': 's1', 'name': 'One'},
              ],
            },
          }),
          hasLength(1),
        );
        expect(
          extractApiMapList({
            'success': true,
            'data': {
              '1': {'id': 's2', 'name': 'Two'},
            },
          }),
          hasLength(1),
        );

        final recordedRequests = <Map<String, dynamic>>[];
        var mode = 'wrapped';
        final dio = Dio()
          ..httpClientAdapter = _MockDioAdapter((options, requestBody) async {
            final path = options.uri.path.replaceFirst('/naiyo_backend/api', '');
            final body = requestBody.isNotEmpty
                ? jsonDecode(requestBody) as Map<String, dynamic>
                : <String, dynamic>{};

            if (path == ApiEndpoints.studios) {
              recordedRequests.add(body);
              if (mode == 'wrapped') {
                return _jsonEnvelope({
                  'studios': [
                    {
                      'id': 'st-wrapped',
                      'name': 'Wrapped Studio',
                      'categories': '["haircutAndFade"]',
                      'amenities': 'AC, Parking',
                      'is_verified': 1,
                      'is_accepting_bookings': 1,
                    },
                  ],
                });
              }
              if (mode == 'home_fallback') {
                return _jsonEnvelope(const <Map<String, dynamic>>[]);
              }
              if (mode == 'location_fallback') {
                if (body['location'] == 'Jabalpur') {
                  return _jsonEnvelope([
                    {
                      'id': 'st-jbp',
                      'name': 'Jabalpur Studio',
                      'city': 'Jabalpur',
                      'is_verified': 1,
                      'is_accepting_bookings': 1,
                    },
                  ]);
                }
                return _jsonEnvelope(const <Map<String, dynamic>>[]);
              }
            }
            if (path == ApiEndpoints.home) {
              if (mode == 'home_fallback') {
                return _jsonEnvelope({
                  'currentLocation': 'Jaipur',
                  'openStudiosCount': 1,
                  'featuredOffer': {'id': 'o1', 'title': 'Offer'},
                  'studios': [
                    {
                      'id': 'st-home',
                      'name': 'From Home Studio',
                      'is_verified': 1,
                      'is_accepting_bookings': 1,
                    },
                  ],
                });
              }
              return _jsonEnvelope({
                'currentLocation': 'Jaipur',
                'openStudiosCount': 0,
                'featuredOffer': {'id': 'o1', 'title': 'Offer'},
                'studios': const <Map<String, dynamic>>[],
              });
            }
            return _jsonEnvelope(const <String, dynamic>{});
          });

        final apiClient = DioApiClient(
          storageService: storage,
          baseUrl: 'http://localhost/naiyo_backend/api',
          dio: dio,
        );
        final repo = CustomerHomeRepositoryImpl(
          apiClient: apiClient,
          locationService: locationService,
        );

        final wrappedFeed = await repo.getHomeFeed(location: 'Jaipur');
        wrappedFeed.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (feed) {
            expect(feed.studios.single.name, 'Wrapped Studio');
            expect(feed.studios.single.amenities, ['AC', 'Parking']);
          },
        );

        mode = 'home_fallback';
        final homeFallbackFeed = await repo.getHomeFeed(location: 'Jaipur');
        homeFallbackFeed.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (feed) =>
              expect(feed.studios.single.name, 'From Home Studio'),
        );

        mode = 'location_fallback';
        final locFallbackFeed = await repo.getHomeFeed(
          location: 'Vijay Nagar, Jabalpur',
          latitude: 23.1815,
          longitude: 79.9864,
        );
        locFallbackFeed.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (feed) =>
              expect(feed.studios.single.name, 'Jabalpur Studio'),
        );
        expect(recordedRequests.last['location'], 'Jabalpur');
      },
    );
  });
}

class _FakeGeocodingClient implements geo.Geocoding {
  _FakeGeocodingClient(this._addresses);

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
