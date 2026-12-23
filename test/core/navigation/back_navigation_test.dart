import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/navigation/home_back_scope.dart';
import 'package:naiyo/core/navigation/root_route_back_scope.dart';

void main() {
  testWidgets('tabs return Home and Home requires two presses to exit', (
    tester,
  ) async {
    var tab = 0;
    var exits = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => HomeBackScope(
            isHome: tab == 0,
            onGoHome: () => setState(() => tab = 0),
            onExit: () => exits++,
            child: Scaffold(
              body: Column(
                children: [
                  Text('Tab $tab'),
                  TextButton(
                    onPressed: () => setState(() => tab = 2),
                    child: const Text('Switch tab'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const Scaffold(body: Text('Inner')),
                      ),
                    ),
                    child: const Text('Open inner'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Switch tab'));
    await tester.pump();
    await tester.tap(find.text('Open inner'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tab 2'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tab 0'), findsOneWidget);
    expect(exits, 0);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Press back again to exit'), findsOneWidget);
    await tester.tap(find.text('Open inner'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 0);
    await tester.tap(find.text('Switch tab'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 0);
    await tester.pump(const Duration(seconds: 3));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 0);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 1);
  });

  testWidgets('a standalone customer route returns to the shell', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.customerSalonDetail,
        getPages: [
          GetPage<void>(
            name: AppRoutes.customerSalonDetail,
            page: () => const RootRouteBackScope(
              routeName: AppRoutes.customerSalonDetail,
              child: Scaffold(body: Text('Detail')),
            ),
          ),
          GetPage<void>(
            name: AppRoutes.customerShell,
            page: () => const Scaffold(body: Text('Home')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    Get.reset();
  });
}
