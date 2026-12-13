import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/category_chips_row.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/featured_offer_card.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/studio_card.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/treatment_showcase_section.dart';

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

  testWidgets('Consumer Home renders top bar, treatment showcase, studios, and nav bar',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    expect(find.text('Current Location'), findsOneWidget);
    expect(find.text('SoHo, New York'), findsOneWidget);
    expect(find.byType(CategoryChipsRow), findsNothing);
    expect(find.byType(FeaturedOfferCard), findsNothing);

    expect(find.byType(TreatmentShowcaseSection), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Skin Care'), findsOneWidget);
    expect(find.text('Hair Care'), findsOneWidget);
    expect(find.text('Treatments'), findsOneWidget);
    expect(find.text('Acne\nTreatment'), findsOneWidget);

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
    expect(find.text('\$38'), findsOneWidget);
    expect(find.text('Book Now'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Atelier Lumière'),
      250,
      scrollable: verticalScrollable,
    );
    expect(find.text('Atelier Lumière'), findsOneWidget);
    expect(find.text('\$45'), findsOneWidget);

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

    expect(find.byType(TreatmentShowcaseSection), findsOneWidget);
    expect(find.text('Golden Avenue'), findsOneWidget);

    // Re-open and tap Use my current location
    await tester.tap(find.text('Golden Avenue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();

    expect(find.byType(TreatmentShowcaseSection), findsOneWidget);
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
    expect(find.text('\$38'), findsOneWidget);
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
    expect(find.text('\$45'), findsOneWidget);
  });

  testWidgets(
      'Treatment showcase section supports category tabs, carousel swipe, favorite toggle, and Book Now',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildCustomerHomeApp());
    await tester.pumpAndSettle();

    final showcase = find.byType(TreatmentShowcaseSection);
    expect(showcase, findsOneWidget);

    // Initial Popular tab displays Acne Treatment first
    expect(
      find.descendant(of: showcase, matching: find.text('Acne\nTreatment')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: showcase,
        matching: find.text('Clear, calm &\nhealthy skin'),
      ),
      findsOneWidget,
    );

    // Swipe carousel to reveal the second Popular slide
    final showcasePageView = find.descendant(
      of: showcase,
      matching: find.byType(PageView),
    );
    await tester.drag(showcasePageView, const Offset(-380, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: showcase,
        matching: find.text('Botanical\nGlow Facial'),
      ),
      findsOneWidget,
    );

    // Switch to Hair Care tab
    await tester.tap(find.text('Hair Care'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: showcase,
        matching: find.text('Precision\nHair & Fade'),
      ),
      findsOneWidget,
    );

    // Switch to Treatments tab
    await tester.ensureVisible(find.text('Treatments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Treatments'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: showcase,
        matching: find.text('Hot Towel\nSpa Ritual'),
      ),
      findsOneWidget,
    );

    // Switch back to Popular tab -> resets to Acne Treatment
    await tester.ensureVisible(find.text('Popular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Popular'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: showcase, matching: find.text('Acne\nTreatment')),
      findsOneWidget,
    );

    // Toggle favorite heart on treatment card
    final favTooltip = find.descendant(
      of: showcase,
      matching: find.byTooltip('Favorite treatment'),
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

    // Tap Book Now on treatment card -> opens CustomerBookingView
    final bookNowBtn = find.descendant(
      of: showcase,
      matching: find.text('Book Now'),
    );
    await tester.tap(bookNowBtn);
    await tester.pumpAndSettle();
    expect(find.text('Book Appointment'), findsOneWidget);
    expect(find.text('Maison Noir Grooming'), findsOneWidget);
  });
}
