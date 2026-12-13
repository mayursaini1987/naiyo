import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Rounded bar chart card displaying bookings across the selected reporting window.
class BookingsBarChartCard extends StatelessWidget {
  const BookingsBarChartCard({
    super.key,
    required this.title,
    required this.dateRangeLabel,
    required this.bars,
  });

  final String title;
  final String dateRangeLabel;
  final List<BookingBarPoint> bars;

  @override
  Widget build(BuildContext context) {
    final maxValue = bars.fold<int>(
      1,
      (currentMax, point) => math.max(currentMax, point.value),
    );

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                dateRangeLabel,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          SizedBox(
            height: 138.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: bars.map((point) {
                final ratio = (point.value / maxValue).clamp(0.15, 1.0);
                final barHeight = 104.h * ratio;
                final barColor = switch (point.highlight) {
                  BarHighlight.regular => AppColorConstants.border,
                  BarHighlight.peak => AppColorConstants.primary,
                  BarHighlight.current => AppColorConstants.verifiedGreen,
                };
                final labelColor = point.highlight == BarHighlight.current
                    ? AppColorConstants.verifiedGreen
                    : AppColorConstants.textSecondary;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(8.r),
                              bottom: Radius.circular(2.r),
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          point.label,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: point.highlight == BarHighlight.current
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: labelColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
