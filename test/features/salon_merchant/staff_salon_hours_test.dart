import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/utils/stylist_assignment_validator.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/controllers/merchant_staff_services_controller.dart';
import 'package:naiyo/features/salon_merchant/staff_services/presentation/views/merchant_staff_view.dart';

class _FakeSalonHoursApi implements ApiClient {
  _FakeSalonHoursApi({
    this.registrationPayload = const <String, dynamic>{},
  });

  final Map<String, dynamic> registrationPayload;
  Map<String, dynamic>? lastStaffPostBody;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    if (path == ApiEndpoints.registration) {
      return Success({'data': registrationPayload});
    }
    if (path == ApiEndpoints.staffCatalog) {
      return const Success({
        'data': [
          {'id': 'role_1', 'name': 'Senior Stylist', 'displayOrder': 1},
        ],
      });
    }
    if (path == ApiEndpoints.serviceCatalog) {
      return const Success({'data': {'categories': []}});
    }
    if (path == ApiEndpoints.staff) {
      return const Success({'data': []});
    }
    if (path == ApiEndpoints.services) {
      return const Success({'data': []});
    }
    throw UnimplementedError('Unexpected GET $path');
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    if (path == ApiEndpoints.staff) {
      lastStaffPostBody = body;
      return Success({
        'data': {'id': 'staff_new', ...?body},
      });
    }
    throw UnimplementedError('Unexpected POST $path');
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) => throw UnimplementedError();
}

void main() {
  tearDown(Get.reset);

  test('getSalonShiftLabel reads opening and closing hours from registration', () async {
    final api = _FakeSalonHoursApi(
      registrationPayload: {
        'onboardingDetails': {
          'businessProfile': {
            'openingTime': '09:00 AM',
            'closingTime': '10:00 PM',
          },
        },
      },
    );
    final repo = MerchantStaffServicesRepositoryImpl(apiClient: api);

    final result = await repo.getSalonShiftLabel();
    expect(result.isSuccess, isTrue);
    expect((result as Success<String>).data, '09:00 AM – 10:00 PM');

    final addResult = await repo.addStaff(
      name: 'Rohan Verma',
      specialty: 'Hair',
      experienceYears: 4,
      shiftLabel: '',
      isIdVerified: true,
      isSelfieVerified: true,
    );
    expect(addResult.isSuccess, isTrue);
    expect(api.lastStaffPostBody?['shiftLabel'], '09:00 AM – 10:00 PM');
  });

  test('stylist matched to salon hours is valid for evening booking slot', () async {
    final api = _FakeSalonHoursApi(
      registrationPayload: {
        'onboardingDetails': {
          'businessProfile': {
            'openingTime': '09:30 AM',
            'closingTime': '09:30 PM',
          },
        },
      },
    );
    final repo = MerchantStaffServicesRepositoryImpl(apiClient: api);
    final shift = ((await repo.getSalonShiftLabel()) as Success<String>).data;

    final stylist = MerchantStaffMember(
      id: 'st_1',
      name: 'Rohan Verma',
      roleDesignation: 'Hair Stylist',
      specialty: 'Hair',
      experienceYears: 4,
      rating: 4.9,
      shiftLabel: shift,
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    );

    final booking = MerchantBooking(
      id: 'bk_1',
      bookingCode: '#NYO-F6635FD9',
      customerName: 'Mayur Saini',
      serviceName: 'Haircut',
      barberName: 'Any stylist',
      timeLabel: 'Tue, Dec 29 - 7:30 PM',
      dateLabel: 'Tue, Dec 29',
      timeSlot: '7:30 PM',
      scheduledAt: DateTime(2026, 12, 29, 19, 30),
      totalMinutes: 30,
      price: 300,
      status: MerchantBookingStatus.pending,
    );

    final validation = StylistAssignmentValidator.validate(
      booking: booking,
      stylist: stylist,
      latestStaff: [stylist],
      latestBookings: const [],
      now: DateTime(2026, 12, 29, 18, 0),
    );
    expect(validation.isValid, isTrue);
    expect(validation.status, StylistAvailabilityStatus.available);
  });

  testWidgets('Add Barber / Stylist sheet pre-fills Shift Hours with salon hours', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = _FakeSalonHoursApi(
      registrationPayload: {
        'onboardingDetails': {
          'businessProfile': {
            'openingTime': '08:30 AM',
            'closingTime': '10:30 PM',
          },
        },
      },
    );
    final repo = MerchantStaffServicesRepositoryImpl(apiClient: api);
    Get.put(MerchantStaffServicesController(repository: repo));

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          home: const MerchantStaffView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Staff'));
    await tester.pumpAndSettle();

    final shiftField = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(shiftField.controller?.text, '08:30 AM – 10:30 PM');
    expect(find.text('Salon hours: 08:30 AM – 10:30 PM'), findsOneWidget);
  });
}
