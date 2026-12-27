import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Interactive 5-star review card rewarding wallet coins after service completion.
class PostSessionFeedbackCard extends StatelessWidget {
  const PostSessionFeedbackCard({
    super.key,
    required this.rating,
    required this.submitted,
    required this.isSubmitting,
    required this.onSelectRating,
    required this.onSubmit,
  });

  final int rating;
  final bool submitted;
  final bool isSubmitting;
  final ValueChanged<int> onSelectRating;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Post-Session Feedback',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              Text(
                submitted ? 'Thank you!' : 'Opens at finish',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: submitted
                      ? AppColorConstants.verifiedGreen
                      : AppColorConstants.textSecondary,
                  fontWeight: submitted ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final filled = starValue <= rating;
              return Padding(
                padding: EdgeInsets.only(right: 6.w),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: submitted ? null : () => onSelectRating(starValue),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 28.r,
                    color: filled
                        ? AppColorConstants.primary
                        : AppColorConstants.textSecondary,
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 14.h),
          ElevatedButton(
            onPressed: submitted || isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColorConstants.secondaryContainer,
              disabledBackgroundColor: AppColorConstants.verifiedBg,
              foregroundColor: AppColorConstants.primary,
              disabledForegroundColor: AppColorConstants.verifiedGreen,
              minimumSize: Size.fromHeight(44.h),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22.r),
              ),
            ),
            child: Text(
              submitted
                  ? 'Review Submitted · +25 Coins Earned'
                  : 'Submit Review & Earn +25 Coins',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
