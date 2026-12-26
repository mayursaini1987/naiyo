import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository_impl.dart';

final class _CapturingApiClient implements ApiClient {
  _CapturingApiClient({this.getResponse, this.postResponse});

  final Result<Map<String, dynamic>>? getResponse;
  final Result<Map<String, dynamic>>? postResponse;

  String? lastGetPath;
  Map<String, String>? lastGetQuery;
  String? lastPostPath;
  Map<String, dynamic>? lastPostBody;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    lastGetPath = path;
    lastGetQuery = queryParameters;
    return getResponse ??
        const ResultError(ServerFailure('No GET response configured.'));
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    lastPostPath = path;
    lastPostBody = body;
    return postResponse ??
        const ResultError(ServerFailure('No POST response configured.'));
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    return const ResultError(ServerFailure('PUT not expected in this test.'));
  }
}

void main() {
  group('MerchantBookingsRepositoryImpl service pricing', () {
    test('fetches studio price by studio and service id', () async {
      final api = _CapturingApiClient(
        getResponse: const Success({
          'data': {
            'studioId': 'studio_1',
            'serviceId': 'sv_1',
            'studioServiceId': 'sv_1',
            'masterServiceId': 'srv_hc_01',
            'name': 'Classic Haircut',
            'category': 'Haircare & Styling',
            'subcategoryName': 'Haircuts & Wash',
            'price': 349.5,
            'durationMinutes': 40,
            'currency': 'INR',
          },
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      final result = await repository.getStudioServicePrice(
        studioId: 'studio_1',
        serviceId: 'srv_hc_01',
      );

      expect(api.lastGetPath, ApiEndpoints.servicesPrice);
      expect(api.lastGetQuery, {
        'serviceId': 'srv_hc_01',
        'studioId': 'studio_1',
      });
      final pricing = (result as Success).data;
      expect(pricing.serviceId, 'sv_1');
      expect(pricing.masterServiceId, 'srv_hc_01');
      expect(pricing.price, 349.5);
      expect(pricing.durationMinutes, 40);
    });

    test('omits studioId query when not provided', () async {
      final api = _CapturingApiClient(
        getResponse: const Success({
          'data': {
            'studioId': 'studio_1',
            'studioServiceId': 'sv_1',
            'masterServiceId': 'srv_hc_01',
            'name': 'Classic Haircut',
            'price': 300,
            'durationMinutes': 30,
          },
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      await repository.getStudioServicePrice(serviceId: 'srv_hc_01');

      expect(api.lastGetQuery, {'serviceId': 'srv_hc_01'});
    });

    test('rejects empty service id without calling API', () async {
      final api = _CapturingApiClient();
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      final result = await repository.getStudioServicePrice(serviceId: '  ');

      expect(api.lastGetPath, isNull);
      expect((result as ResultError).failure, isA<ValidationFailure>());
    });

    test('offline fallback provides catalog and price', () async {
      final repository = MerchantBookingsRepositoryImpl();

      final catalogResult = await repository.getServiceCatalog();
      final catalog = (catalogResult as Success).data;
      expect(catalog.categories, isNotEmpty);
      final service =
          catalog.categories.first.subcategories.first.services.first;

      final priceResult = await repository.getStudioServicePrice(
        serviceId: service.id,
      );
      final pricing = (priceResult as Success).data;
      expect(pricing.serviceId, service.id);
      expect(pricing.price, greaterThan(0));
      expect(pricing.durationMinutes, greaterThan(0));
    });
  });

  group('MerchantBookingsRepositoryImpl walk-in booking', () {
    test('sends arrival and selected service ids to backend', () async {
      final api = _CapturingApiClient(
        postResponse: const Success({
          'data': {
            'id': 'bk_1',
            'booking_code': 'NYO-ABC123',
            'customer_name': 'Riya',
            'service_name': 'Classic Haircut',
            'barber_name': 'Julien M.',
            'dateTimeLabel': '01 Jan 2027 · 10:30 AM',
            'price': 349.5,
            'status': 'upcoming',
            'total_minutes': 40,
          },
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);
      final base = DateTime.now().add(const Duration(days: 1));
      final scheduledAt = DateTime(base.year, base.month, base.day, 10, 30);

      final result = await repository.createWalkInBooking(
        customerName: ' Riya ',
        serviceName: ' Classic Haircut ',
        barberName: ' Julien M. ',
        price: 349.5,
        scheduledAt: scheduledAt,
        totalMinutes: 40,
        studioServiceId: 'sv_1',
        masterServiceId: 'srv_hc_01',
      );

      expect(api.lastPostPath, ApiEndpoints.bookingsWalkIn);
      final body = api.lastPostBody!;
      expect(body['customerName'], 'Riya');
      expect(body['serviceName'], 'Classic Haircut');
      expect(body['barberName'], 'Julien M.');
      expect(body['price'], 349.5);
      expect(body['totalMinutes'], 40);
      expect(body['serviceId'], 'sv_1');
      expect(body['masterServiceId'], 'srv_hc_01');
      expect(body['scheduledAt'], scheduledAt.toUtc().toIso8601String());
      expect(body['dateLabel'], isNotEmpty);
      expect(body['timeSlot'], isNotEmpty);
      expect(body['dateTimeLabel'], contains('·'));
      final booking = (result as Success).data;
      expect(booking.id, 'bk_1');
      expect(booking.status, MerchantBookingStatus.upcoming);
    });

    test('rejects past arrival before calling API', () async {
      final api = _CapturingApiClient();
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      final result = await repository.createWalkInBooking(
        customerName: 'Riya',
        serviceName: 'Classic Haircut',
        barberName: 'Julien M.',
        price: 349.5,
        scheduledAt: DateTime.now().subtract(const Duration(days: 1)),
        totalMinutes: 40,
        studioServiceId: 'sv_1',
        masterServiceId: 'srv_hc_01',
      );

      expect(api.lastPostPath, isNull);
      expect((result as ResultError).failure, isA<ValidationFailure>());
    });

    test('looks up existing consumer by phone number', () async {
      final api = _CapturingApiClient(
        getResponse: const Success({
          'data': {
            'found': true,
            'id': 'usr_1',
            'name': 'Aarav Sharma',
            'phoneNumber': '9876543210',
            'clientType': 'client',
          },
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      final result = await repository.getClientByPhoneNumber(' 9876543210 ');

      expect(api.lastGetPath, ApiEndpoints.bookingsClientByPhone);
      expect(api.lastGetQuery, {'phoneNumber': '9876543210'});
      final lookup = (result as Success).data;
      expect(lookup.found, isTrue);
      expect(lookup.id, 'usr_1');
      expect(lookup.name, 'Aarav Sharma');
      expect(lookup.clientType, 'client');
    });

    test('sends phone number and client type with walk-in booking', () async {
      final api = _CapturingApiClient(
        postResponse: const Success({
          'data': {
            'id': 'bk_2',
            'booking_code': 'NYO-DEF456',
            'customer_name': 'Neha',
            'service_name': 'Classic Haircut',
            'barber_name': 'Julien M.',
            'dateTimeLabel': '01 Jan 2027 · 10:30 AM',
            'price': 349.5,
            'status': 'upcoming',
            'total_minutes': 40,
          },
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);
      final base = DateTime.now().add(const Duration(days: 1));
      final scheduledAt = DateTime(base.year, base.month, base.day, 10, 30);

      await repository.createWalkInBooking(
        customerName: 'Neha',
        customerPhone: '9876500000',
        clientType: 'prospect',
        serviceName: 'Classic Haircut',
        barberName: 'Julien M.',
        price: 349.5,
        scheduledAt: scheduledAt,
        totalMinutes: 40,
        studioServiceId: 'sv_1',
        masterServiceId: 'srv_hc_01',
      );

      final body = api.lastPostBody!;
      expect(body['phoneNumber'], '9876500000');
      expect(body['clientType'], 'prospect');
    });
  });

  group('MerchantBookingsRepositoryImpl staff lookup', () {
    test('fetches existing salon stylists from staff endpoint', () async {
      final api = _CapturingApiClient(
        getResponse: const Success({
          'data': [
            {
              'id': 'staff_1',
              'name': 'Riya K.',
              'roleDesignation': 'Senior Stylist',
            },
            {
              'id': 'staff_2',
              'name': '  ',
            },
            {
              'id': 'staff_3',
              'name': 'Arjun P.',
              'roleDesignation': 'Master Barber',
            },
          ],
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      final result = await repository.getStaff();

      expect(api.lastGetPath, ApiEndpoints.staff);
      final staff = (result as Success).data;
      expect(staff.map((m) => m.name).toList(), ['Riya K.', 'Arjun P.']);
    });

    test('offline fallback provides existing stylists', () async {
      final repository = MerchantBookingsRepositoryImpl();

      final result = await repository.getStaff();
      final staff = (result as Success).data;
      expect(staff, isNotEmpty);
    });
  });

  group('MerchantBookingsRepositoryImpl studio services', () {
    test('fetches only active salon services from services endpoint', () async {
      final api = _CapturingApiClient(
        getResponse: const Success({
          'data': [
            {
              'id': 'sv_1',
              'masterServiceId': 'srv_hc_01',
              'name': 'Classic Haircut',
              'category': 'Haircare & Styling',
              'price': 350,
              'durationMinutes': 30,
              'isActive': true,
            },
            {
              'id': 'sv_2',
              'masterServiceId': 'srv_hc_02',
              'name': 'Inactive Service',
              'category': 'Haircare & Styling',
              'price': 500,
              'durationMinutes': 45,
              'isActive': false,
            },
            {
              'id': 'sv_3',
              'masterServiceId': 'srv_hc_03',
              'name': '  ',
              'category': 'Haircare & Styling',
              'price': 200,
              'durationMinutes': 20,
              'isActive': true,
            },
          ],
        }),
      );
      final repository = MerchantBookingsRepositoryImpl(apiClient: api);

      final result = await repository.getServices();

      expect(api.lastGetPath, ApiEndpoints.services);
      final services = (result as Success).data;
      expect(services.map((s) => s.name).toList(), ['Classic Haircut']);
    });

    test('offline fallback provides salon services', () async {
      final repository = MerchantBookingsRepositoryImpl();

      final result = await repository.getServices();
      final services = (result as Success).data;
      expect(services, isNotEmpty);
    });
  });
}
