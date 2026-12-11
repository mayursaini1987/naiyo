import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Category of an in-app notification.
enum AppNotificationType { booking, chairSync, promo, payout, system }

/// Domain entity representing an in-app notification item.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    required this.role,
    this.isRead = false,
    this.targetRoute,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final AppNotificationType type;
  final UserRole role;
  final bool isRead;
  final String? targetRoute;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      type: type,
      role: role,
      isRead: isRead ?? this.isRead,
      targetRoute: targetRoute,
    );
  }
}
