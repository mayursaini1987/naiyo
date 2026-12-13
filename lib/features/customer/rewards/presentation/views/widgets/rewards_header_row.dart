import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Header row for Naiyo Rewards with wallet coins badge.
class RewardsHeaderRow extends StatelessWidget {
  const RewardsHeaderRow({
    super.key,
    required this.coinsBalance,
  });

  final int coinsBalance;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Naiyo Rewards',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Earn wallet coins on every session',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: AppColorConstants.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14.r,
                height: 14.r,
                decoration: const BoxDecoration(
                  color: AppColorConstants.verifiedGreen,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                '$coinsBalance Coins',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
