import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/features/shared/notifications/data/repository/notifications_repository.dart';
import 'package:naiyo/features/shared/notifications/data/repository/notifications_repository_impl.dart';
import 'package:naiyo/features/shared/notifications/presentation/controllers/notifications_controller.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NotificationsRepository>()) {
      Get.lazyPut<NotificationsRepository>(
        () => NotificationsRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
        ),
        fenix: true,
      );
    }
    Get.lazyPut<NotificationsController>(
      () => NotificationsController(
        repository: Get.find<NotificationsRepository>(),
      ),
    );
  }
}
