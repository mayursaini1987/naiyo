import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/notifications/data/models/app_notification.dart';

/// Contract for fetching and updating user notifications.
abstract interface class NotificationsRepository {
  Future<Result<List<AppNotification>>> getNotifications(UserRole role);
  Future<Result<void>> markAsRead(String notificationId);
  Future<Result<void>> markAllAsRead(UserRole role);
}
