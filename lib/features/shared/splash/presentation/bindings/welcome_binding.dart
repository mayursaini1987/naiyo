import 'package:get/get.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/features/shared/splash/presentation/viewmodels/welcome_viewmodel.dart';

/// Dependency injection binding for the Welcome screen.
class WelcomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WelcomeViewModel>(
      () => WelcomeViewModel(
        permissionService: Get.find<PermissionService>(),
      ),
    );
  }
}
