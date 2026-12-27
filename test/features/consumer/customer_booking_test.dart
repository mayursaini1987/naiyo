import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/barber_option_card.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp(String initialRoute) {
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

  void setMobileViewport(WidgetTester tester, {Size size = const Size(412, 920)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Booking screen renders service summary, date pills, 2-col time grid, 3 stylists, and Confirm Booking',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    expect(find.text('Book Appointment'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);

    expect(find.text('Atelier Cut & Beard'), findsOneWidget);
    expect(find.text('₹48'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('Service summary'), findsOneWidget);

    expect(find.text('Select Date'), findsOneWidget);
    expect(find.text('Mon 12'), findsOneWidget);
    expect(find.text('Tue 13'), findsOneWidget);
    expect(find.text('Wed 14'), findsOneWidget);
    expect(find.text('Thu 15'), findsOneWidget);
    expect(find.text('Fri 16'), findsOneWidget);

    expect(find.text('Select Time'), findsOneWidget);
    expect(find.text('10:00 AM'), findsOneWidget);
    expect(find.text('11:30 AM'), findsOneWidget);
    expect(find.text('1:00 PM'), findsOneWidget);
    expect(find.text('2:30 PM'), findsOneWidget);
    expect(find.text('4:00 PM'), findsOneWidget);
    expect(find.text('5:30 PM'), findsOneWidget);

    expect(find.text('Choose Stylist'), findsOneWidget);
    expect(find.text('Optional'), findsOneWidget);
    expect(find.text('Julien M.'), findsOneWidget);
    expect(find.text('Master Barber'), findsOneWidget);
    expect(find.text('Elena V.'), findsOneWidget);
    expect(find.text('Senior Stylist'), findsOneWidget);
    expect(find.text('Marcus C.'), findsOneWidget);
    expect(find.text('Beard Specialist'), findsOneWidget);
    expect(find.text('4.9 (42 reviews)'), findsOneWidget);
    expect(find.text('4.8 (36 reviews)'), findsOneWidget);
    expect(find.text('4.9 (29 reviews)'), findsOneWidget);

    // Choose Stylist is rendered before Select Date and Select Time.
    expect(
      tester.getTopLeft(find.text('Choose Stylist')).dy,
      lessThan(tester.getTopLeft(find.text('Select Date')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Select Date')).dy,
      lessThan(tester.getTopLeft(find.text('Select Time')).dy),
    );

    // No barber is selected by default.
    final barberCards = tester.widgetList<BarberOptionCard>(
      find.byType(BarberOptionCard),
    );
    expect(barberCards.isNotEmpty, isTrue);
    expect(barberCards.every((card) => !card.isSelected), isTrue);

    expect(find.text('Request Booking'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Reward'), findsOneWidget);
    expect(find.text('Booking'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Service summary sheet switches services, Request Booking opens sheet, and flow reaches Request Sent screen',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    // Open Service summary sheet and switch service
    await tester.tap(find.text('Service summary'));
    await tester.pumpAndSettle();

    expect(find.text('Service Summary'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('45 min · Selected'), findsOneWidget);
    expect(find.text('Signature Skin Fade'), findsOneWidget);

    await tester.tap(find.text('Signature Skin Fade'));
    await tester.pumpAndSettle();
    expect(find.text('35 min · Selected'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Signature Skin Fade'), findsOneWidget);
    expect(find.text('₹38'), findsOneWidget);
    expect(find.text('35 min'), findsOneWidget);

    // Select Date, Time, and Stylist
    await tester.tap(find.text('Tue 13'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2:30 PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elena V.'));
    await tester.pumpAndSettle();

    // Tap Request Booking to open Review & Send Request sheet
    await tester.ensureVisible(find.text('Request Booking'));
    await tester.tap(find.text('Request Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Review & Send Request'), findsOneWidget);
    expect(find.text('Estimated Total'), findsOneWidget);
    expect(find.text('Payment & Offers'), findsNothing);
    expect(find.text('Apple Pay'), findsNothing);
    expect(find.text('Tue, Dec 13 · 2:30 PM'), findsOneWidget);
    expect(find.text('Stylist: Elena V.'), findsOneWidget);
    expect(find.text('Send Booking Request'), findsOneWidget);

    await tester.ensureVisible(find.text('Send Booking Request'));
    await tester.tap(find.text('Send Booking Request'));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent!'), findsOneWidget);
    expect(
      find.text(
        'Your booking request has been sent to the salon for approval.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'No payment charged yet — we’ll ask for payment once the salon confirms your booking.',
      ),
      findsOneWidget,
    );
    expect(find.text('View My Bookings'), findsOneWidget);
    expect(find.text('Back to home'), findsOneWidget);

    await tester.tap(find.text('View My Bookings'));
    await tester.pumpAndSettle();

    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Cancel Request'), findsOneWidget);
  });

  testWidgets('Booking screen renders cleanly without overflow on compact 360x640 viewport',
      (WidgetTester tester) async {
    setMobileViewport(tester, size: const Size(360, 640));
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    expect(find.text('Book Appointment'), findsOneWidget);
    expect(find.text('Choose Stylist'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Select Date'),
      150,
      scrollable: verticalScroll,
    );
    expect(find.text('Select Date'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Request Booking'),
      150,
      scrollable: verticalScroll,
    );
    await tester.ensureVisible(find.text('Request Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Review & Send Request'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PaymentSuccessView animates in and navigates Back to home',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerPaymentSuccess));

    // Mid-animation frame before settling
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Request Sent!'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(
      find.text(
        'Your booking request has been sent to the salon for approval.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Back'), findsOneWidget);

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Studios'), findsOneWidget);
  });

  testWidgets('Bottom navigation from CustomerBookingView returns to selected CustomerShell tab',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(verticalScroll, const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();
    expect(find.text('Book Appointment'), findsOneWidget);

    await tester.tap(find.text('Reward'));
    await tester.pumpAndSettle();
    expect(find.text('Naiyo Rewards'), findsOneWidget);
  });

  testWidgets('Book Now from Consumer Home navigates to CustomerBookingView',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    final verticalScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(verticalScroll, const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    expect(find.text('Book Appointment'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Service summary'), findsOneWidget);
  });

  testWidgets(
      'Consumer Bookings tab renders Upcoming, Completed, Cancelled, Remind me, Cancel, and View E-Receipt',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerShell));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsOneWidget);
    expect(find.text('Aug 28, 2024 - 10:00 AM'), findsOneWidget);
    expect(find.text('Glamour Haven'), findsNWidgets(2));
    expect(find.text('G8502 Preston Rd. Inglewood'), findsNWidgets(2));
    expect(find.text('Remind me'), findsNWidgets(2));
    expect(find.text('Cancel'), findsNWidgets(2));
    expect(find.text('View E-Receipt'), findsNWidgets(2));

    // Toggle Remind me switch
    final firstSwitch = find.bySemanticsLabel('Remind me').first;
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();

    // Cancel first booking via confirmation bottom sheet
    await tester.tap(find.text('Cancel').first);
    await tester.pumpAndSettle();
    expect(find.text('Cancel Booking?'), findsOneWidget);
    await tester.tap(find.text('Yes, Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsNothing);

    // Switch to Completed tab
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
    expect(find.text('Re-Book'), findsWidgets);

    // Switch to Cancelled tab and verify newly cancelled booking appears
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsOneWidget);

    // Search filters bookings
    await tester.tap(find.bySemanticsLabel('Search bookings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Atelier');
    await tester.pumpAndSettle();
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('Aug 25, 2024 - 10:00 AM'), findsNothing);
  });

  test('BarberProfileModel and SalonServiceItemModel do not inject hardcoded photos, ratings, or review counts', () {
    final barberWithoutOptional = BarberProfileModel.fromJson({
      'id': 'st_priya',
      'name': 'Priya Verma',
    });
    expect(barberWithoutOptional.avatarUrl, isNull);
    expect(barberWithoutOptional.rating, 0.0);
    expect(barberWithoutOptional.reviewCount, 0);
    expect(barberWithoutOptional.availableSlot, isEmpty);

    final barberWithSnakeCase = BarberProfileModel.fromJson({
      'id': 'st_saif',
      'name': 'Saif Faraz',
      'role_designation': 'Senior Stylist',
      'specialty': 'Haircut',
      'rating': '4.6',
      'review_count': 12,
      'photo_url': 'https://example.com/saif.jpg',
      'shift_label': '11:00 AM – 8:00 PM',
    });
    expect(barberWithSnakeCase.avatarUrl, 'https://example.com/saif.jpg');
    expect(barberWithSnakeCase.rating, 4.6);
    expect(barberWithSnakeCase.reviewCount, 12);
    expect(barberWithSnakeCase.roleDesignation, 'Senior Stylist');
    expect(barberWithSnakeCase.specialty, 'Haircut');
    expect(barberWithSnakeCase.availableSlot, '11:00 AM – 8:00 PM');

    final serviceWithoutImage = SalonServiceItemModel.fromJson({
      'id': 'srv_1',
      'name': 'Classic Cut',
      'duration_minutes': 35,
      'price': '100',
    });
    expect(serviceWithoutImage.imageAsset, isNull);
    expect(serviceWithoutImage.durationMinutes, 35);
    expect(serviceWithoutImage.price, 100.0);
  });

  testWidgets('BarberOptionCard shows initial fallback and New label when avatar, rating, and reviews are absent',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    final barber = BarberProfileModel.fromJson({
      'id': 'st_priya',
      'name': 'Priya Verma',
      'specialty': 'Hair Coloring',
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: BarberOptionCard(
                barber: barber,
                isSelected: true,
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('P'), findsOneWidget);
    expect(find.text('Priya Verma'), findsOneWidget);
    expect(find.text('Hair Coloring'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.textContaining('32 reviews'), findsNothing);
    expect(find.textContaining('4.8'), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('Consumer can book without selecting a stylist and can deselect a chosen stylist',
      (WidgetTester tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildApp(AppRoutes.customerBooking));
    await tester.pumpAndSettle();

    // Select and then deselect a stylist using the Clear action.
    await tester.tap(find.text('Elena V.'));
    await tester.pumpAndSettle();
    expect(find.text('Clear'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Optional'), findsOneWidget);

    // Select and then deselect by tapping the same stylist again.
    await tester.tap(find.text('Julien M.'));
    await tester.pumpAndSettle();
    expect(find.text('Clear'), findsOneWidget);
    await tester.tap(find.text('Julien M.'));
    await tester.pumpAndSettle();
    expect(find.text('Optional'), findsOneWidget);

    // Submit booking request without choosing any stylist.
    await tester.ensureVisible(find.text('Request Booking'));
    await tester.tap(find.text('Request Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Review & Send Request'), findsOneWidget);
    expect(find.text('Stylist: Any Available Stylist'), findsOneWidget);

    await tester.ensureVisible(find.text('Send Booking Request'));
    await tester.tap(find.text('Send Booking Request'));
    await tester.pumpAndSettle();

    expect(find.text('Request Sent!'), findsOneWidget);
  });
}
