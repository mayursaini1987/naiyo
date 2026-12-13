import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/notifications/data/models/app_notification.dart';
import 'package:naiyo/features/shared/notifications/presentation/controllers/notifications_controller.dart';

/// Shared Notifications screen displaying booking, chair-sync, promo, and payout alerts.
class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Notifications'),
        actions: [
          Obx(() {
            if (controller.unreadCount == 0) {
              return const SizedBox.shrink();
            }
            return TextButton(
              onPressed: controller.markAllAsRead,
              child: Text(
                'Mark all read',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.primary,
                ),
              ),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.notifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final items = controller.notifications;
          if (items.isEmpty) {
            final err = controller.errorMessage.value;
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      err ?? 'You have no notifications yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    if (err != null) ...[
                      SizedBox(height: 12.h),
                      ElevatedButton(
                        onPressed: controller.loadNotifications,
                        child: const Text('Retry'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
            itemCount: items.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final item = items[index];
              return _NotificationCard(
                notification: item,
                onTap: () => controller.openNotification(item),
              );
            },
          );
        }),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor, iconBg) = _styleForType(notification.type);

    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: notification.isRead
                  ? AppColorConstants.border
                  : AppColorConstants.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, size: 20.r, color: iconColor),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: AppColorConstants.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      notification.timeAgo,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, Color, Color) _styleForType(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.chairSync:
        return (
          Icons.qr_code_2_rounded,
          AppColorConstants.verifiedGreen,
          AppColorConstants.verifiedBg,
        );
      case AppNotificationType.promo:
        return (
          Icons.card_giftcard_outlined,
          AppColorConstants.primary,
          AppColorConstants.secondaryContainer,
        );
      case AppNotificationType.payout:
        return (
          Icons.account_balance_wallet_outlined,
          AppColorConstants.verifiedGreen,
          AppColorConstants.verifiedBg,
        );
      case AppNotificationType.booking:
      case AppNotificationType.system:
        return (
          Icons.notifications_active_outlined,
          AppColorConstants.primary,
          AppColorConstants.secondaryContainer,
        );
    }
  }
}
