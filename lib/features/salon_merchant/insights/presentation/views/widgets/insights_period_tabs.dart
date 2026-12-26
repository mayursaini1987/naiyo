import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/insights_period.dart';

/// Segmented period switcher for Today, This Week, and This Month studio stats.
class InsightsPeriodTabs extends StatelessWidget {
  const InsightsPeriodTabs({
    super.key,
    required this.selectedPeriod,
    required this.onSelect,
  });

  final InsightsPeriod selectedPeriod;
  final ValueChanged<InsightsPeriod> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Row(
        children: InsightsPeriod.values.map((period) {
          final isSelected = period == selectedPeriod;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(24.r),
              onTap: () => onSelect(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(vertical: 11.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColorConstants.primary
                      : AppColorConstants.transparent,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Text(
                  period.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColorConstants.white
                        : AppColorConstants.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
