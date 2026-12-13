import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/http_api_client.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';

/// Registers app-wide singleton dependencies at startup.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<StorageService>()) {
      Get.put<StorageService>(InMemoryStorageService(), permanent: true);
    }
    if (!Get.isRegistered<PermissionService>()) {
      Get.put<PermissionService>(DefaultPermissionService(), permanent: true);
    }
    if (!Get.isRegistered<ApiClient>()) {
      Get.put<ApiClient>(
        HttpApiClient(storageService: Get.find<StorageService>()),
        permanent: true,
      );
    }
  }
}
