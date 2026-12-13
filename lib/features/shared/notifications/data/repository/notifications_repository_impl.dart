import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/notifications/data/models/app_notification.dart';
import 'package:naiyo/features/shared/notifications/data/repository/notifications_repository.dart';

final class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

  final List<AppNotification> _items = [
    const AppNotification(
      id: 'notif_cust_1',
      title: 'Chair 02 is Live',
      message:
          'Your Atelier Cut & Beard session (#NYO-4829) with Julien M. is underway.',
      timeAgo: '4m ago',
      type: AppNotificationType.chairSync,
      role: UserRole.consumer,
      isRead: false,
      targetRoute: AppRoutes.customerServiceSession,
    ),
    const AppNotification(
      id: 'notif_cust_2',
      title: '1 Free Spin Unlocked',
      message: 'Spin the Naiyo Rewards wheel to win up to 100 bonus coins.',
      timeAgo: '2h ago',
      type: AppNotificationType.promo,
      role: UserRole.consumer,
      isRead: false,
    ),
    const AppNotification(
      id: 'notif_cust_3',
      title: 'Booking Confirmed · #NYO-4829',
      message: 'Upfront pass issued for Maison Noir Grooming at 4:00 PM.',
      timeAgo: 'Yesterday',
      type: AppNotificationType.booking,
      role: UserRole.consumer,
      isRead: true,
      targetRoute: AppRoutes.customerBookingTicket,
    ),
    const AppNotification(
      id: 'notif_merchant_1',
      title: 'Next Client Arriving at 4:30 PM',
      message:
          'Rohan Kapoor (#NYO-4830) booked Signature Skin Fade with Elena V.',
      timeAgo: '6m ago',
      type: AppNotificationType.booking,
      role: UserRole.merchant,
      isRead: false,
    ),
    const AppNotification(
      id: 'notif_merchant_2',
      title: 'Staff & Shop Check In Progress',
      message: 'Verification step 3 of 4 is active. Estimated 6h remaining.',
      timeAgo: '1h ago',
      type: AppNotificationType.system,
      role: UserRole.merchant,
      isRead: false,
      targetRoute: AppRoutes.merchantRegistration,
    ),
    const AppNotification(
      id: 'notif_merchant_3',
      title: 'Instant Payout Ready',
      message: '\$1,240.00 is cleared in your Naiyo Wallet for HDFC ••4821.',
      timeAgo: 'Yesterday',
      type: AppNotificationType.payout,
      role: UserRole.merchant,
      isRead: true,
    ),
  ];

  @override
  Future<Result<List<AppNotification>>> getNotifications(UserRole role) async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.notifications);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final items = extractApiMapList(envelope)
              .map(AppNotification.fromJson)
              .toList();
          return Success(items);
        },
      );
    }

    try {
      final filtered = _items.where((item) => item.role == role).toList();
      return Success(List<AppNotification>.unmodifiable(filtered));
    } catch (e) {
      return ResultError(ServerFailure('Unable to load notifications: $e'));
    }
  }

  @override
  Future<Result<void>> markAsRead(String notificationId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.notificationsMarkRead,
        body: {'id': notificationId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (_) => const Success(null),
      );
    }

    try {
      final index = _items.indexWhere((item) => item.id == notificationId);
      if (index != -1) {
        _items[index] = _items[index].copyWith(isRead: true);
      }
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update notification: $e'));
    }
  }

  @override
  Future<Result<void>> markAllAsRead(UserRole role) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(ApiEndpoints.notificationsMarkAllRead);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (_) => const Success(null),
      );
    }

    try {
      for (var i = 0; i < _items.length; i++) {
        if (_items[i].role == role && !_items[i].isRead) {
          _items[i] = _items[i].copyWith(isRead: true);
        }
      }
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Unable to mark all as read: $e'));
    }
  }
}
