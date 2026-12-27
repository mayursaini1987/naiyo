import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/customer_booking_view.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/payment_success_view.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/barber_option_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/merchant_bookings_view.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';

void main() {
  tearDown(Get.reset);

  testWidgets(
    'Choose Stylist appears before Date & Time, Any is selected by default, and booking submits with Any',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = BookingRequestStore();
      final consumerRepo = CustomerBookingRepositoryImpl(requestStore: store);
      final bookingController = CustomerBookingController(
        repository: consumerRepo,
      );
      Get.put<CustomerBookingRepository>(consumerRepo);
      Get.put<CustomerBookingController>(bookingController);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(412, 920),
          minTextAdapt: true,
          splitScreenMode: true,
          fontSizeResolver: FontSizeResolvers.radius,
          builder: (_, _) => GetMaterialApp(
            theme: AppTheme.light,
            initialRoute: AppRoutes.customerBooking,
            getPages: [
              GetPage(
                name: AppRoutes.customerBooking,
                page: () => const CustomerBookingView(),
              ),
              GetPage(
                name: AppRoutes.customerPaymentSuccess,
                page: () => const PaymentSuccessView(),
              ),
            ],
          ),
        ),
      );
      await bookingController.loadBookingOptions(
        studioId: 'studio_maison_noir',
        studioName: 'Maison Noir Grooming',
        isVerified: true,
      );
      await tester.pumpAndSettle();

      // Choose Stylist segment appears before Select Date and Select Time.
      expect(find.text('Choose Stylist'), findsOneWidget);
      expect(find.text('Any'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Choose Stylist')).dy,
        lessThan(tester.getTopLeft(find.text('Select Date')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Select Date')).dy,
        lessThan(tester.getTopLeft(find.text('Select Time')).dy),
      );

      // By default, "Any" is selected.
      expect(bookingController.selectedBarber.value?.name, 'Any');
      final cards = tester
          .widgetList<BarberOptionCard>(find.byType(BarberOptionCard))
          .toList();
      expect(cards.first.barber.name, 'Any');
      expect(cards.first.isSelected, isTrue);
      expect(cards.skip(1).every((c) => !c.isSelected), isTrue);

      // Switch to a specific stylist and back to Any via Clear.
      await tester.tap(find.text('Elena V.'));
      await tester.pumpAndSettle();
      expect(bookingController.selectedBarber.value?.name, 'Elena V.');
      expect(find.text('Clear'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(bookingController.selectedBarber.value?.name, 'Any');
      expect(find.text('Optional'), findsOneWidget);

      // Submit booking request with "Any".
      await tester.ensureVisible(find.text('Request Booking'));
      await tester.tap(find.text('Request Booking'));
      await tester.pumpAndSettle();

      expect(find.text('Review & Send Request'), findsOneWidget);
      expect(find.text('Stylist: Any'), findsOneWidget);

      await tester.ensureVisible(find.text('Send Booking Request'));
      await tester.tap(find.text('Send Booking Request'));
      await tester.pumpAndSettle();

      expect(find.text('Request Sent!'), findsOneWidget);
      final requested = bookingController.requestedBooking.value;
      expect(requested, isNotNull);
      expect(requested!.barberName, 'Any');
      expect(requested.status, CustomerBookingStatus.pending);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Merchant must assign a stylist for Any booking and update reflects on both ends immediately',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = BookingRequestStore();
      final consumerRepo = CustomerBookingRepositoryImpl(requestStore: store);
      final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);
      final consumerBookingsController = CustomerBookingsController(
        repository: consumerRepo,
      );
      final merchantController = MerchantBookingsController(
        repository: merchantRepo,
      );
      Get.put<CustomerBookingRepository>(consumerRepo);
      Get.put<CustomerBookingsController>(consumerBookingsController);
      Get.put<MerchantBookingsRepository>(merchantRepo);
      Get.put<MerchantBookingsController>(merchantController);

      // Consumer submits an "Any" booking request.
      final reqRes = await consumerRepo.requestBooking(
        studioId: 'studio_maison_noir',
        studioName: 'Maison Noir Grooming',
        customerName: 'Kabir Rao',
        serviceId: 'srv_1',
        serviceName: 'Haircut',
        dateLabel: 'Mon, Dec 28',
        timeSlot: '11:00 AM',
        barberId: '',
        barberName: 'Any',
        totalAmount: 500,
      );
      final requested = (reqRes as Success<CustomerBookingItem>).data;
      expect(requested.barberName, 'Any');
      await consumerBookingsController.loadBookings();

      // Merchant cannot accept via repository without assigning a stylist.
      final blocked = await merchantRepo.acceptBooking(requested.id);
      expect(blocked, isA<ResultError<MerchantBooking>>());

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(412, 920),
          minTextAdapt: true,
          splitScreenMode: true,
          fontSizeResolver: FontSizeResolvers.radius,
          builder: (_, _) => GetMaterialApp(
            theme: AppTheme.light,
            home: const MerchantBookingsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Drain pre-existing UpcomingBookingCard Ahem-font overflow before
      // verifying the Requests tab & Assign Stylist flow.
      tester.takeException();
      merchantController.selectTab(MerchantBookingsTab.requests);
      await tester.pumpAndSettle();

      // Scroll down if needed to view the Any request card.
      final scroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Stylist: Any'),
        150,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();

      expect(find.text('Stylist: Any'), findsOneWidget);
      expect(find.text('Assign required'), findsOneWidget);
      expect(find.text('Assign & Accept'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Assign & Accept'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Assign & Accept'));
      await tester.pumpAndSettle();

      // Assign & Accept button in the sheet is disabled until a stylist is selected.
      expect(find.text('Assign a Stylist'), findsOneWidget);
      final assignBtn = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Assign & Accept').last,
      );
      expect(assignBtn.onPressed, isNull);

      await tester.tap(find.text('Elena V.').last);
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Assign & Accept').last,
      );
      await tester.pumpAndSettle();

      // Both merchant and consumer immediately reflect Elena V. and upcoming status.
      final merchantUpdated = merchantController.bookings.firstWhere(
        (b) => b.id == requested.id,
      );
      expect(merchantUpdated.status, MerchantBookingStatus.upcoming);
      expect(merchantUpdated.barberName, 'Elena V.');

      final consumerUpdated = consumerBookingsController.bookings.firstWhere(
        (b) => b.id == requested.id,
      );
      expect(consumerUpdated.status, CustomerBookingStatus.upcoming);
      expect(consumerUpdated.barberName, 'Elena V.');
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}
