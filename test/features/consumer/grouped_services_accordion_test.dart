import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/grouped_services_accordion.dart';

void main() {
  const services = [
    SalonServiceItem(
      id: 's1',
      name: 'Classic Cut',
      durationMinutes: 30,
      shortTagline: 'Scissors & finish',
      fullDescription: 'Scissors & finish',
      price: 300,
      category: 'Hair',
      subCategory: 'Haircut',
    ),
    SalonServiceItem(
      id: 's2',
      name: 'Skin Fade',
      durationMinutes: 40,
      shortTagline: 'Zero fade',
      fullDescription: 'Zero fade',
      price: 400,
      category: 'Hair',
      subCategory: 'Haircut',
    ),
    SalonServiceItem(
      id: 's3',
      name: 'Beard Trim',
      durationMinutes: 20,
      shortTagline: 'Hot towel shave',
      fullDescription: 'Hot towel shave',
      price: 200,
      category: 'Grooming',
      subCategory: 'Beard',
    ),
  ];

  Widget buildHarness() {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        home: Scaffold(
          body: _TestHost(services: services),
        ),
      ),
    );
  }

  testWidgets(
    'groups services by sub-category, expands on tap, and allows multiple selections within and across sub-categories',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildHarness());
      await tester.pumpAndSettle();

      // Category headers are rendered.
      expect(find.text('Haircut'), findsOneWidget);
      expect(find.text('Beard'), findsOneWidget);
      expect(find.text('+ Add'), findsWidgets);
      expect(find.byIcon(Icons.schedule_rounded), findsWidgets);

      // Select Classic Cut in Haircut.
      await tester.tap(find.text('Classic Cut'));
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Select Skin Fade in same sub-category -> both remain selected (2 selected).
      await tester.tap(find.text('Skin Fade'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);

      // Expand Beard sub-category and select Beard Trim -> 3 selected across sub-categories.
      await tester.tap(find.text('Beard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beard Trim'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      expect(find.text('1 selected'), findsOneWidget);
      expect(find.text('Added'), findsNWidgets(3));

      // Collapse Beard -> shows selected service name in collapsed subtitle.
      await tester.tap(find.text('Beard'));
      await tester.pumpAndSettle();
      expect(find.text('1 service · Beard Trim'), findsOneWidget);

      // Toggle Skin Fade off -> back to 1 selected in Haircut.
      await tester.tap(find.text('Skin Fade'));
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsNWidgets(2));
    },
  );

  testWidgets(
    'shows all services in a single expandable accordion when singleGroupTitle is provided',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            home: Scaffold(
              body: _TestHost(
                services: services,
                singleGroupTitle: 'All Services',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Single header with total count instead of separate sub-category headers.
      expect(find.text('All Services'), findsOneWidget);
      expect(find.text('3 services'), findsOneWidget);
      expect(find.text('Haircut'), findsNothing);
      expect(find.text('Beard'), findsNothing);

      // All service rows are visible with their own sub-categories.
      expect(find.text('Classic Cut'), findsOneWidget);
      expect(find.text('Skin Fade'), findsOneWidget);
      expect(find.text('Beard Trim'), findsOneWidget);
      expect(find.textContaining('Haircut'), findsNWidgets(2));
      expect(find.textContaining('Beard'), findsAtLeastNWidgets(1));

      // Collapse and expand the single accordion.
      await tester.tap(find.text('All Services'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All Services'));
      await tester.pumpAndSettle();
      expect(find.text('Beard Trim'), findsOneWidget);
    },
  );
}

class _TestHost extends StatefulWidget {
  const _TestHost({required this.services, this.singleGroupTitle});

  final List<SalonServiceItem> services;
  final String? singleGroupTitle;

  @override
  State<_TestHost> createState() => _TestHostState();
}

class _TestHostState extends State<_TestHost> {
  final Set<String> _selectedIds = <String>{};

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GroupedServicesAccordion(
        services: widget.services,
        selectedServiceIds: _selectedIds,
        singleGroupTitle: widget.singleGroupTitle,
        onToggleService: (service) {
          setState(() {
            if (!_selectedIds.add(service.id)) {
              _selectedIds.remove(service.id);
            }
          });
        },
      ),
    );
  }
}
