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

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] as String? ?? 'system').toLowerCase();
    final parsedType = switch (rawType) {
      'booking' => AppNotificationType.booking,
      'chairsync' || 'chair_sync' => AppNotificationType.chairSync,
      'promo' => AppNotificationType.promo,
      'payout' => AppNotificationType.payout,
      _ => AppNotificationType.system,
    };

    return AppNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      timeAgo: (json['timeAgo'] ?? json['time_ago']) as String? ?? '',
      type: parsedType,
      role: UserRole.fromString(json['role'] as String?),
      isRead: (json['isRead'] ?? json['is_read']) == true,
      targetRoute: (json['targetRoute'] ?? json['target_route']) as String?,
    );
  }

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
