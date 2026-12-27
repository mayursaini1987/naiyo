import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Summary card highlighting current verification step, studio name, and remaining SLA time.
class VerificationStatusCard extends StatelessWidget {
  const VerificationStatusCard({
    super.key,
    required this.status,
  });

  final StudioVerificationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In Review · Step ${status.currentStep} of ${status.totalSteps}',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  status.studioName,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Estimated completion: ${status.estimatedRemaining}',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 46.r,
            height: 46.r,
            decoration: const BoxDecoration(
              color: AppColorConstants.verifiedBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.hourglass_bottom_rounded,
              size: 22.r,
              color: AppColorConstants.verifiedGreen,
            ),
          ),
        ],
      ),
    );
  }
}
