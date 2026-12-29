import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/customer_bookings_view.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/customer_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository_impl.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';

void main() {
  tearDown(Get.reset);

  test('Full lifecycle: request -> merchant proposes new time -> consumer accepts', () async {
    final store = BookingRequestStore();
    final customerRepo = CustomerBookingRepositoryImpl(requestStore: store);
    final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);

    final createRes = await customerRepo.requestBooking(
      studioId: 'studio_1',
      studioName: 'Maison Noir',
      customerName: 'Ananya Sharma',
      serviceId: 'srv_1',
      serviceName: 'Haircut',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM',
      barberId: 'b_1',
      barberName: 'Julien M.',
      totalAmount: 48,
    );
    expect(createRes, isA<Success<CustomerBookingItem>>());
    final requested = (createRes as Success<CustomerBookingItem>).data;
    expect(requested.status, CustomerBookingStatus.pending);
    expect(requested.isPaid, isFalse);
    expect(requested.needsPayment, isFalse);

    // Attempting payment before merchant confirmation is rejected
    final prematurePay = await customerRepo.payForBooking(
      bookingId: requested.id,
      paymentMethod: 'UPI',
    );
    expect(prematurePay, isA<ResultError<CustomerBookingItem>>());

    // Merchant sees it as pending
    final merchantListRes = await merchantRepo.getBookings();
    final merchantItems = (merchantListRes as Success).data;
    final foundPending = merchantItems.firstWhere((b) => b.id == requested.id);
    expect(foundPending.status, MerchantBookingStatus.pending);

    // Merchant proposes a new time
    final proposeRes = await merchantRepo.proposeNewTime(
      bookingId: requested.id,
      dateLabel: 'Sat, Dec 27',
      timeSlot: '3:00 PM',
      note: 'Julien is free at 3 PM',
    );
    expect(proposeRes, isA<Success>());

    // Consumer sees timeProposed with the new timing and note
    final customerListRes = await customerRepo.getCustomerBookings();
    final customerItems = (customerListRes as Success<List<CustomerBookingItem>>).data;
    final proposedItem = customerItems.firstWhere((b) => b.id == requested.id);
    expect(proposedItem.status, CustomerBookingStatus.timeProposed);
    expect(proposedItem.proposedDateLabel, 'Sat, Dec 27');
    expect(proposedItem.proposedTimeSlot, '3:00 PM');
    expect(proposedItem.merchantNote, 'Julien is free at 3 PM');

    // Consumer accepts the new time
    final acceptRes = await customerRepo.respondToTimeProposal(
      bookingId: requested.id,
      accept: true,
    );
    expect(acceptRes, isA<Success<CustomerBookingItem>>());
    final accepted = (acceptRes as Success<CustomerBookingItem>).data;
    expect(accepted.status, CustomerBookingStatus.upcoming);
    expect(accepted.isPaid, isFalse);
    expect(accepted.needsPayment, isTrue);
    expect(accepted.dateLabel, 'Sat, Dec 27');
    expect(accepted.timeSlot, '3:00 PM');

    // Consumer can now complete payment after confirmation
    final payRes = await customerRepo.payForBooking(
      bookingId: requested.id,
      paymentMethod: 'UPI',
    );
    expect(payRes, isA<Success<CustomerBookingItem>>());
    final paid = (payRes as Success<CustomerBookingItem>).data;
    expect(paid.isPaid, isTrue);
    expect(paid.needsPayment, isFalse);
    expect(paid.paymentMethod, 'UPI');

    // Merchant now sees it as upcoming at the new time
    final merchantAfterRes = await merchantRepo.getBookings();
    final merchantAfter = (merchantAfterRes as Success).data;
    final updatedMerchant = merchantAfter.firstWhere((b) => b.id == requested.id);
    expect(updatedMerchant.status, MerchantBookingStatus.upcoming);
    expect(updatedMerchant.timeLabel, 'Sat, Dec 27 · 3:00 PM');
  });

  test('Full lifecycle: request -> merchant proposes new time -> consumer declines', () async {
    final store = BookingRequestStore();
    final customerRepo = CustomerBookingRepositoryImpl(requestStore: store);
    final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);

    final requested = ((await customerRepo.requestBooking(
      studioId: 'studio_1',
      studioName: 'Maison Noir',
      customerName: 'Ananya Sharma',
      serviceId: 'srv_1',
      serviceName: 'Haircut',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM',
      barberId: 'b_1',
      barberName: 'Julien M.',
      totalAmount: 48,
    )) as Success<CustomerBookingItem>)
        .data;

    await merchantRepo.proposeNewTime(
      bookingId: requested.id,
      dateLabel: 'Sat, Dec 27',
      timeSlot: '4:30 PM',
    );

    final declineRes = await customerRepo.respondToTimeProposal(
      bookingId: requested.id,
      accept: false,
    );
    final declined = (declineRes as Success<CustomerBookingItem>).data;
    expect(declined.status, CustomerBookingStatus.cancelled);
    expect(declined.cancelReason, contains('declined'));

    final merchantAfter = ((await merchantRepo.getBookings()) as Success).data;
    final updatedMerchant = merchantAfter.firstWhere((b) => b.id == requested.id);
    expect(updatedMerchant.status, MerchantBookingStatus.cancelled);
  });

  test('Full lifecycle: request -> merchant rejects directly', () async {
    final store = BookingRequestStore();
    final customerRepo = CustomerBookingRepositoryImpl(requestStore: store);
    final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);

    final requested = ((await customerRepo.requestBooking(
      studioId: 'studio_1',
      studioName: 'Maison Noir',
      customerName: 'Ananya Sharma',
      serviceId: 'srv_1',
      serviceName: 'Haircut',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM',
      barberId: 'b_1',
      barberName: 'Julien M.',
      totalAmount: 48,
    )) as Success<CustomerBookingItem>)
        .data;

    final rejectRes = await merchantRepo.rejectBooking(
      bookingId: requested.id,
      reason: 'Salon closed for maintenance',
    );
    expect(rejectRes, isA<Success>());

    final customerList = ((await customerRepo.getCustomerBookings()) as Success<List<CustomerBookingItem>>).data;
    final updated = customerList.firstWhere((b) => b.id == requested.id);
    expect(updated.status, CustomerBookingStatus.cancelled);
    expect(updated.cancelReason, 'Salon closed for maintenance');
  });

  testWidgets('CustomerBookingsView shows Time Offered banner and Accept/Decline actions', (tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = BookingRequestStore();
    final customerRepo = CustomerBookingRepositoryImpl(requestStore: store);
    final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);

    final requested = ((await customerRepo.requestBooking(
      studioId: 'studio_1',
      studioName: 'Atelier Lumière',
      customerName: 'Ananya Sharma',
      serviceId: 'srv_1',
      serviceName: 'Skin Fade',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM',
      barberId: 'b_1',
      barberName: 'Elena V.',
      totalAmount: 38,
    )) as Success<CustomerBookingItem>)
        .data;

    await merchantRepo.proposeNewTime(
      bookingId: requested.id,
      dateLabel: 'Sat, Dec 27',
      timeSlot: '3:00 PM',
      note: 'Stylist available then',
    );

    Get.put<CustomerBookingRepository>(customerRepo);
    Get.put<CustomerBookingsController>(
      CustomerBookingsController(repository: customerRepo),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          home: const CustomerBookingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bookingCard = find.byWidgetPredicate(
      (widget) =>
          widget is CustomerBookingCard &&
          widget.booking.serviceName == 'Skin Fade',
    );
    expect(bookingCard, findsOneWidget);

    expect(find.text('Time Offered'), findsOneWidget);
    expect(find.text('New time offered: Sat, Dec 27 · 3:00 PM'), findsOneWidget);
    expect(find.text('Stylist available then'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
    expect(find.text('Accept New Time'), findsOneWidget);
    expect(
      find.descendant(of: bookingCard, matching: find.text('Directions')),
      findsOneWidget,
    );

    await tester.tap(find.text('Accept New Time'));
    await tester.pumpAndSettle();

    expect(find.text('Time Offered'), findsNothing);
    expect(find.text('Sat, Dec 27 - 3:00 PM'), findsWidgets);
    expect(find.text('Payment Due'), findsOneWidget);
    expect(find.text('Pay ₹38'), findsOneWidget);
    expect(
      find.descendant(of: bookingCard, matching: find.text('Directions')),
      findsOneWidget,
    );

    await tester.tap(find.text('Pay ₹38'));
    await tester.pumpAndSettle();

    expect(find.text('Complete Payment'), findsOneWidget);
    expect(find.text('Total Due'), findsOneWidget);
    expect(find.text('Confirm & Pay · ₹38.00'), findsOneWidget);

    await tester.tap(find.text('UPI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm & Pay · ₹38.00'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Due'), findsNothing);
    expect(find.text('View E-Receipt'), findsWidgets);
    expect(
      find.descendant(of: bookingCard, matching: find.text('Directions')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: bookingCard, matching: find.text('Directions')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Studio Location'), findsOneWidget);
  });
}
