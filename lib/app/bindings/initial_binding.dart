import 'package:get/get.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';

/// Registers app-wide singleton dependencies at startup.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<StorageService>(InMemoryStorageService(), permanent: true);
    Get.put<PermissionService>(DefaultPermissionService(), permanent: true);
  }
}
