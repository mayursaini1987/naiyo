import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/bindings/initial_binding.dart';
import 'package:naiyo/app/routes/app_pages.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/bookings_bar_chart_card.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/hourly_bookings_chart_card.dart';

void main() {
  tearDown(Get.reset);

  Widget buildMerchantApp() {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.merchantShell,
        getPages: AppPages.routes,
      ),
    );
  }

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget buildHourlyCard(List<BookingBarPoint> bars) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: HourlyBookingsChartCard(
              title: 'Bookings by hour',
              dateRangeLabel: 'Dec 27, 2026',
              bars: bars,
            ),
          ),
        ),
      ),
    );
  }

  List<BookingBarPoint> hourlyBars(Map<int, int> bookingsByHour) {
    return [
      for (var hour = 0; hour < 24; hour++)
        BookingBarPoint(
          label: '${hour.toString().padLeft(2, '0')}:00',
          value: bookingsByHour[hour] ?? 0,
        ),
    ];
  }

  testWidgets(
    'Merchant Insights tab renders clear summary, KPIs, chart, and growth cards',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildMerchantApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Insights'));
      await tester.pumpAndSettle();

      expect(find.text('How your shop is doing'), findsOneWidget);
      expect(find.text('Top 5% in SoHo'), findsOneWidget);

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('This Month'), findsOneWidget);

      expect(
        find.text(
          'This week, you earned ₹3,420 from 76 bookings (+14% vs last week).',
        ),
        findsOneWidget,
      );

      expect(find.text('Earnings'), findsOneWidget);
      expect(find.text('₹3,420'), findsOneWidget);
      expect(find.text('+14% vs last week'), findsOneWidget);
      expect(find.text('Bookings Done'), findsOneWidget);
      expect(find.text('76'), findsOneWidget);
      expect(find.text('98% started on time'), findsOneWidget);

      expect(find.text('Bookings by Day'), findsOneWidget);
      expect(find.text('Nov 29 – Dec 5'), findsOneWidget);
      expect(find.text('Sat: 17 bookings · Busiest'), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Busiest'), findsOneWidget);
      expect(find.text('Latest'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Get More Bookings'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Get More Bookings'), findsOneWidget);
      expect(find.text('Show Up Higher in Search'), findsOneWidget);
      expect(find.text('See Membership Plans'), findsOneWidget);
      expect(find.text('Promote Your Shop Nearby'), findsOneWidget);
    },
  );

  testWidgets('Tapping a chart bar and ranking badge reveals helpful details', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thu'));
    await tester.pumpAndSettle();
    expect(find.text('Thu: 12 bookings'), findsOneWidget);

    await tester.tap(find.text('Top 5% in SoHo'));
    await tester.pumpAndSettle();
    expect(find.text('Got it'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
  });

  testWidgets('Switching Today and This Month tabs updates Insights metrics', (
    WidgetTester tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(buildMerchantApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(
      find.text('Today, you earned ₹540 from 12 bookings (+9% vs yesterday).'),
      findsOneWidget,
    );
    expect(find.text('₹540'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.byType(HourlyBookingsChartCard), findsOneWidget);
    expect(find.byType(BookingsBarChartCard), findsNothing);
    expect(find.text('Peak: 6 PM'), findsOneWidget);
    expect(find.text('6 PM: 6 bookings'), findsOneWidget);
    expect(find.text('9 AM'), findsOneWidget);
    expect(find.text('12 PM'), findsOneWidget);
    expect(find.text('3 PM'), findsOneWidget);
    expect(find.text('6 PM'), findsOneWidget);
    expect(find.text('9 PM'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);

    await tester.tap(find.text('This Month'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This month, you earned ₹14,280 from 312 bookings (+18% vs last month).',
      ),
      findsOneWidget,
    );
    expect(find.text('₹14,280'), findsOneWidget);
    expect(find.text('312'), findsOneWidget);
    expect(find.byType(HourlyBookingsChartCard), findsNothing);
    expect(find.byType(BookingsBarChartCard), findsOneWidget);
    expect(find.text('Bookings by Week'), findsOneWidget);
  });

  testWidgets(
    'Hourly area chart shows peak summary, axes, and tappable tooltip',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildHourlyCard(hourlyBars({13: 1})));
      await tester.pumpAndSettle();

      expect(find.text('Bookings by hour'), findsOneWidget);
      expect(find.text('Dec 27, 2026'), findsOneWidget);
      expect(find.text('Peak: 1 PM'), findsOneWidget);
      expect(find.text('1 PM: 1 booking'), findsOneWidget);
      expect(find.text('9 AM'), findsOneWidget);
      expect(find.text('12 PM'), findsOneWidget);
      expect(find.text('3 PM'), findsOneWidget);
      expect(find.text('6 PM'), findsOneWidget);
      expect(find.text('9 PM'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('0.5'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final chartPaint = find.descendant(
        of: find.byType(HourlyBookingsChartCard),
        matching: find.byType(CustomPaint),
      );
      final chartRect = tester.getRect(chartPaint);
      final plotLeft = chartRect.left + 32;
      final plotRight = chartRect.right - 18;
      final threePmX = plotLeft + (plotRight - plotLeft) * (6 / 12);
      await tester.tapAt(Offset(threePmX, chartRect.top + 100));
      await tester.pumpAndSettle();

      expect(find.text('Peak: 1 PM'), findsOneWidget);
      expect(find.text('3 PM: 0 bookings'), findsOneWidget);
      expect(find.text('1 PM: 1 booking'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Hourly area chart shows a friendly empty state with no bookings',
    (WidgetTester tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(buildHourlyCard(hourlyBars({})));
      await tester.pumpAndSettle();

      expect(find.text('No bookings yet today'), findsOneWidget);
      expect(find.textContaining('Peak:'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(HourlyBookingsChartCard),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
