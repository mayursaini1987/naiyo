import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/services/permission_service.dart';

/// Controller managing Welcome screen permissions and customer/owner auth entry.
class WelcomeController extends GetxController {
  WelcomeController({this._permissionService});

  final PermissionService? _permissionService;

  final RxBool locationEnabled = true.obs;
  final RxBool notificationsEnabled = true.obs;

  Future<void> toggleLocationPermission() async {
    if (locationEnabled.value) {
      locationEnabled.value = false;
      return;
    }
    final status =
        await _permissionService?.requestLocationPermission() ??
            AppPermissionStatus.granted;
    locationEnabled.value = status == AppPermissionStatus.granted;
  }

  Future<void> toggleNotificationPermission() async {
    if (notificationsEnabled.value) {
      notificationsEnabled.value = false;
      return;
    }
    final status =
        await _permissionService?.requestNotificationPermission() ??
            AppPermissionStatus.granted;
    notificationsEnabled.value = status == AppPermissionStatus.granted;
  }

  void openCustomerAuth() {
    Get.toNamed(AppRoutes.login, arguments: 'customer');
  }

  void openOwnerAuth() {
    Get.toNamed(AppRoutes.login, arguments: 'salonOwner');
  }
}
