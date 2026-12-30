import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/views/barber_profile_view.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_detail_view.dart';

void main() {
  tearDown(Get.reset);

  const testStudio = SalonStudio(
    id: 'studio_1',
    name: 'Crown & Blade',
    isVerified: true,
    rating: 4.8,
    distanceKm: 1.2,
    nextSlot: '11:00 AM',
    startingPrice: 300,
    address: '42 MG Road, Bengaluru',
    categories: [StudioCategory.haircutAndFade],
  );

  const testBarber = BarberProfile(
    id: 'barber_arjun',
    name: 'Arjun Sharma',
    rating: 4.9,
    reviewCount: 48,
    availableSlot: '10:30 AM',
    roleDesignation: 'Master Barber',
    specialty: 'Skin Fade & Beard Sculpt',
    experienceYears: 7,
    bio: 'Specialist in modern fades and classic razor finishes.',
    isOnFloor: true,
    isVerified: true,
  );

  const testServices = <SalonServiceItem>[
    SalonServiceItem(
      id: 'svc_1',
      name: 'Precision Haircut',
      durationMinutes: 30,
      shortTagline: 'Hair',
      fullDescription: 'Clean scissor and clipper cut.',
      price: 400,
    ),
    SalonServiceItem(
      id: 'svc_2',
      name: 'Beard Trim & Shape',
      durationMinutes: 20,
      shortTagline: 'Beard',
      fullDescription: 'Hot towel beard sculpt.',
      price: 250,
    ),
  ];

  Widget buildApp({required Widget home, List<GetPage<dynamic>>? pages}) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        home: home,
        getPages: pages,
      ),
    );
  }

  test('BarberProfileModel parses extended profile fields', () {
    final model = BarberProfileModel.fromJson({
      'id': 'b1',
      'name': 'Rohan Verma',
      'rating': 4.7,
      'review_count': 21,
      'available_slot': '2:00 PM',
      'role_designation': 'Senior Stylist',
      'specialty': 'Textured Crop',
      'experience_years': 5,
      'bio': 'Focused on effortless daily styles.',
      'is_on_floor': true,
      'is_id_verified': true,
      'is_selfie_verified': true,
    });

    expect(model.experienceYears, 5);
    expect(model.bio, 'Focused on effortless daily styles.');
    expect(model.isOnFloor, isTrue);
    expect(model.isVerified, isTrue);
  });

  testWidgets(
    'Tapping a barber card in SalonDetailView navigates to BarberProfileView',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          home: const SalonDetailView(studio: testStudio),
          pages: [
            GetPage(
              name: AppRoutes.customerBarberProfile,
              page: BarberProfileView.new,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Barbers'));
      await tester.pumpAndSettle();

      final barberCard = find.text('Julien M.');
      await tester.ensureVisible(barberCard);
      await tester.tap(barberCard);
      await tester.pumpAndSettle();

      expect(find.byType(BarberProfileView), findsOneWidget);
      expect(find.text('Stylist Profile'), findsOneWidget);
      expect(find.text('Julien M.'), findsOneWidget);
      expect(find.text('Master Barber'), findsOneWidget);
      expect(find.text('Crown & Blade'), findsOneWidget);
      expect(find.text('Book with Julien'), findsOneWidget);
    },
  );

  testWidgets(
    'BarberProfileView renders profile details and passes barber on booking',
    (WidgetTester tester) async {
      dynamic capturedArgs;

      await tester.pumpWidget(
        buildApp(
          home: const BarberProfileView(
            barber: testBarber,
            studio: testStudio,
            services: testServices,
          ),
          pages: [
            GetPage(
              name: AppRoutes.customerBooking,
              page: () {
                capturedArgs = Get.arguments;
                return const Scaffold(body: Text('Booking Screen'));
              },
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Arjun Sharma'), findsOneWidget);
      expect(find.text('Master Barber'), findsOneWidget);
      expect(find.text('Crown & Blade'), findsOneWidget);
      expect(find.text('Available on floor'), findsOneWidget);
      expect(find.text('4.9'), findsOneWidget);
      expect(find.text('7 yrs'), findsOneWidget);
      expect(find.text('48'), findsOneWidget);
      expect(
        find.text('Specialist in modern fades and classic razor finishes.'),
        findsOneWidget,
      );
      expect(find.text('Skin Fade & Beard Sculpt'), findsOneWidget);
      expect(find.text('10:30 AM'), findsOneWidget);
      expect(find.text('42 MG Road, Bengaluru'), findsOneWidget);

      await tester.ensureVisible(find.text('Precision Haircut'));
      await tester.tap(find.text('Precision Haircut'));
      await tester.pumpAndSettle();

      expect(find.text('1 selected'), findsOneWidget);

      await tester.tap(find.text('Book with Arjun'));
      await tester.pumpAndSettle();

      expect(find.text('Booking Screen'), findsOneWidget);
      expect(capturedArgs, isA<Map<String, dynamic>>());
      final args = capturedArgs as Map<String, dynamic>;
      expect(args['barberId'], 'barber_arjun');
      expect(args['barber'], testBarber);
      expect(args['studio'], testStudio);
      expect((args['selectedServices'] as List).length, 1);
    },
  );
}
