import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/consumer/service_session/data/repository/service_session_repository.dart';
import 'package:naiyo/features/consumer/service_session/data/repository/service_session_repository_impl.dart';
import 'package:naiyo/features/consumer/service_session/presentation/controllers/service_session_controller.dart';

class ServiceSessionBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ServiceSessionRepository>()) {
      Get.lazyPut<ServiceSessionRepository>(
        () => ServiceSessionRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
      );
    }
    if (!Get.isRegistered<CustomerServiceSessionController>()) {
      Get.lazyPut<CustomerServiceSessionController>(
        () => CustomerServiceSessionController(
          repository: Get.find<ServiceSessionRepository>(),
        ),
      );
    }
  }
}
