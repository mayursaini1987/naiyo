import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/studio_insights.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Side-by-side Revenue and Completed Cuts KPI summary cards.
class InsightsKpiRow extends StatelessWidget {
  const InsightsKpiRow({
    super.key,
    required this.insights,
  });

  final StudioInsights insights;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            label: insights.revenueLabel,
            value: insights.formattedRevenue,
            footer: insights.revenueDelta,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _KpiCard(
            label: 'Completed Cuts',
            value: '${insights.completedCuts}',
            footer: insights.onTimeSyncText,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.footer,
  });

  final String label;
  final String value;
  final String footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            footer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w600,
              color: AppColorConstants.verifiedGreen,
            ),
          ),
        ],
      ),
    );
  }
}
