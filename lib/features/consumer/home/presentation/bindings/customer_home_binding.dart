import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository_impl.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';

/// Registers dependencies for the Consumer Home discovery feature.
class CustomerHomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CurrentLocationService>()) {
      Get.put<CurrentLocationService>(
        CurrentLocationService(
          storageService: Get.isRegistered<StorageService>()
              ? Get.find<StorageService>()
              : null,
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<CustomerHomeRepository>()) {
      Get.lazyPut<CustomerHomeRepository>(
        () => CustomerHomeRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
          locationService: Get.find<CurrentLocationService>(),
          placesService: Get.isRegistered<GooglePlacesService>()
              ? Get.find<GooglePlacesService>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<CustomerHomeController>()) {
      Get.lazyPut<CustomerHomeController>(
        () => CustomerHomeController(
          repository: Get.find<CustomerHomeRepository>(),
        ),
      );
    }
  }
}
