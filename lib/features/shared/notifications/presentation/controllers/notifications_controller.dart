import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/notifications/data/models/app_notification.dart';
import 'package:naiyo/features/shared/notifications/data/repository/notifications_repository.dart';

/// GetX Controller managing the Notifications feed and read state.
class NotificationsController extends GetxController {
  NotificationsController({required this._repository});

  final NotificationsRepository _repository;

  final RxList<AppNotification> notifications = <AppNotification>[].obs;
  final Rx<UserRole> activeRole = UserRole.customer.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  int get unreadCount => notifications.where((item) => !item.isRead).length;

  @override
  void onInit() {
    super.onInit();
    activeRole.value = _resolveRole();
    loadNotifications();
  }

  UserRole _resolveRole() {
    final arg = Get.arguments;
    if (arg is UserRole) return arg;
    if (arg is String) return UserRole.fromString(arg);
    if (Get.isRegistered<StorageService>()) {
      final stored = Get.find<StorageService>().readString(AppConstants.keyUserRole);
      if (stored != null && stored.isNotEmpty) {
        return UserRole.fromString(stored);
      }
    }
    return UserRole.customer;
  }

  Future<void> loadNotifications() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getNotifications(activeRole.value);
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: notifications.assignAll,
    );
  }

  Future<void> openNotification(AppNotification item) async {
    if (!item.isRead) {
      await _repository.markAsRead(item.id);
      notifications.assignAll(
        notifications.map((n) => n.id == item.id ? n.copyWith(isRead: true) : n),
      );
    }

    final route = item.targetRoute;
    if (route != null && route.isNotEmpty && route != AppRoutes.notifications) {
      Get.toNamed<void>(route);
    }
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead(activeRole.value);
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)),
    );
  }
}
