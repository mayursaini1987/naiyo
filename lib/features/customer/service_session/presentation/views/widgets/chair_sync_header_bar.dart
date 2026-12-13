import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top bar for Chair Sync Pass displaying booking ID and In Chair status badge.
class ChairSyncHeaderBar extends StatelessWidget {
  const ChairSyncHeaderBar({
    super.key,
    required this.bookingId,
    required this.isInChair,
    required this.onBack,
  });

  final String bookingId;
  final bool isInChair;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 12.h),
          child: Row(
            children: [
              Material(
                color: AppColorConstants.cardSurface,
                shape: const CircleBorder(
                  side: BorderSide(color: AppColorConstants.border),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: SizedBox(
                    width: 40.r,
                    height: 40.r,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 20.r,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chair Sync Pass',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      '#$bookingId',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 11.w,
                  vertical: 6.h,
                ),
                decoration: BoxDecoration(
                  color: AppColorConstants.verifiedBg,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7.r,
                      height: 7.r,
                      decoration: const BoxDecoration(
                        color: AppColorConstants.verifiedGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      isInChair ? 'In Chair' : 'Completed',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.verifiedGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColorConstants.border),
      ],
    );
  }
}
