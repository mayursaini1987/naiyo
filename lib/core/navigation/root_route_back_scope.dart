import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Keeps a route opened as the sole route from closing the app on back.
/// Pushed routes retain the navigator's normal pop behavior.
class RootRouteBackScope extends StatelessWidget {
  const RootRouteBackScope({
    super.key,
    required this.routeName,
    required this.child,
  });

  final String routeName;
  final Widget child;

  String? _fallbackRoute() {
    if (routeName == AppRoutes.landing) return null;
    if (routeName == AppRoutes.merchantRegistration) return AppRoutes.landing;
    if (routeName.startsWith('${AppRoutes.customerShell}/')) {
      return AppRoutes.customerShell;
    }
    if (routeName.startsWith('${AppRoutes.merchantShell}/')) {
      return AppRoutes.merchantShell;
    }
    if (routeName == AppRoutes.notifications) {
      final args = Get.arguments;
      final storedRole = Get.isRegistered<StorageService>()
          ? Get.find<StorageService>().readString(AppConstants.keyUserRole)
          : null;
      final role = args is UserRole
          ? args
          : UserRole.fromString(args is String ? args : storedRole ?? '');
      return role == UserRole.merchant
          ? AppRoutes.merchantShell
          : AppRoutes.customerShell;
    }
    return AppRoutes.landing;
  }

  @override
  Widget build(BuildContext context) {
    final isFirst = ModalRoute.of(context)?.isFirst ?? false;
    return PopScope<Object?>(
      canPop: !isFirst,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || !isFirst) return;
        final fallback = _fallbackRoute();
        if (fallback != null) Get.offAllNamed<void>(fallback);
      },
      child: child,
    );
  }
}
