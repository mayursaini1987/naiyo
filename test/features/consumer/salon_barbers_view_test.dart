import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/views/barber_profile_view.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_barbers_view.dart';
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

  testWidgets(
    'Tapping View All beside Meet Our Barbers opens SalonBarbersView and lists all barbers',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          home: const SalonDetailView(studio: testStudio),
          pages: [
            GetPage(
              name: AppRoutes.customerSalonBarbers,
              page: SalonBarbersView.new,
            ),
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

      final viewAllButton = find.text('View All');
      await tester.ensureVisible(viewAllButton);
      expect(viewAllButton, findsOneWidget);

      await tester.tap(viewAllButton);
      await tester.pumpAndSettle();

      expect(find.byType(SalonBarbersView), findsOneWidget);
      expect(find.text('Barbers & Stylists'), findsOneWidget);
      expect(find.text('Crown & Blade'), findsOneWidget);
      expect(find.text('Julien M.'), findsOneWidget);

      await tester.tap(find.text('Julien M.'));
      await tester.pumpAndSettle();

      expect(find.byType(BarberProfileView), findsOneWidget);
      expect(find.text('Stylist Profile'), findsOneWidget);
    },
  );
}
