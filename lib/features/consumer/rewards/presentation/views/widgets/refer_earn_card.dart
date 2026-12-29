import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Refer & Earn card showing referral code and Share Link action button.
class ReferEarnCard extends StatelessWidget {
  const ReferEarnCard({
    super.key,
    required this.title,
    required this.description,
    required this.referralCode,
    required this.onShareTap,
  });

  final String title;
  final String description;
  final String referralCode;
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            description,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              height: 1.4,
              color: AppColorConstants.textSecondary,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 6.w, 6.h),
            decoration: BoxDecoration(
              color: AppColorConstants.surface,
              borderRadius: BorderRadius.circular(26.r),
              border: Border.all(color: AppColorConstants.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    referralCode,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6.sp,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                ElevatedButton(
                  onPressed: onShareTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size(0, 38.h),
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                  ),
                  child: Text(
                    'Share Link',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
