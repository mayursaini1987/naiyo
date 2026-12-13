import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Header displaying Verified Studio badge, studio name, notifications bell, and merchant avatar (P).
class MerchantHeaderBar extends StatelessWidget {
  const MerchantHeaderBar({
    super.key,
    required this.studioName,
    required this.isVerified,
    required this.hasUnreadNotifications,
    required this.merchantInitial,
    required this.onNotificationsTap,
    required this.onProfileTap,
  });

  final String studioName;
  final bool isVerified;
  final bool hasUnreadNotifications;
  final String merchantInitial;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isVerified) ...[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 13.5.r,
                        color: AppColorConstants.verifiedGreen,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        'Verified Studio',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 6.h),
              ],
              Text(
                studioName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        Material(
          color: AppColorConstants.cardSurface,
          shape: const CircleBorder(
            side: BorderSide(color: AppColorConstants.border),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onNotificationsTap,
            child: SizedBox(
              width: 42.r,
              height: 42.r,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 21.r,
                    color: AppColorConstants.textPrimary,
                  ),
                  if (hasUnreadNotifications)
                    Positioned(
                      top: 10.r,
                      right: 11.r,
                      child: Container(
                        width: 7.r,
                        height: 7.r,
                        decoration: const BoxDecoration(
                          color: AppColorConstants.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Material(
          color: AppColorConstants.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onProfileTap,
            child: SizedBox(
              width: 42.r,
              height: 42.r,
              child: Center(
                child: Text(
                  merchantInitial,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
