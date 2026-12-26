import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/studio_insights.dart';

/// Friendly growth section showing simple ways to get more local bookings.
class InsightsSuggestionsSection extends StatelessWidget {
  const InsightsSuggestionsSection({
    super.key,
    required this.insights,
    required this.onExploreMembership,
    required this.onRunLocalAds,
  });

  final StudioInsights insights;
  final VoidCallback onExploreMembership;
  final VoidCallback onRunLocalAds;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Get More Bookings',
          style: TextStyle(
            fontSize: AppFontSizes.heading.sp,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.workspace_premium_outlined,
                      size: 20.r,
                      color: AppColorConstants.primary,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insights.membershipTitle,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          insights.membershipDescription,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            height: 1.4,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              ElevatedButton(
                onPressed: onExploreMembership,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(46.h),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  textStyle: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('See Membership Plans'),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Material(
          color: AppColorConstants.cardSurface,
          borderRadius: BorderRadius.circular(22.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(22.r),
            onTap: onRunLocalAds,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(color: AppColorConstants.border),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.campaign_outlined,
                      size: 20.r,
                      color: AppColorConstants.primary,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insights.adsTitle,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          insights.adsSubtitle,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
