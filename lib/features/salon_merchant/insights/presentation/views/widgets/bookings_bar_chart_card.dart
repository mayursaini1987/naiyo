import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';

/// Interactive rounded bar chart card with direct value labels, legend, and tap-to-inspect.
class BookingsBarChartCard extends StatefulWidget {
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
  State<BookingsBarChartCard> createState() => _BookingsBarChartCardState();
}

class _BookingsBarChartCardState extends State<BookingsBarChartCard> {
  int? _selectedIndex;

  int get _busiestIndex {
    if (widget.bars.isEmpty) return -1;
    var bestIdx = 0;
    for (var i = 1; i < widget.bars.length; i++) {
      if (widget.bars[i].value > widget.bars[bestIdx].value) {
        bestIdx = i;
      }
    }
    return bestIdx;
  }

  String _barDetailText(int index) {
    final point = widget.bars[index];
    final noun = point.value == 1 ? 'booking' : 'bookings';
    final tag = switch (point.highlight) {
      BarHighlight.peak => ' · Busiest',
      BarHighlight.current => ' · Latest',
      BarHighlight.regular => '',
    };
    return '${point.label}: ${point.value} $noun$tag';
  }

  @override
  Widget build(BuildContext context) {
    final bars = widget.bars;
    final maxValue = bars.fold<int>(
      1,
      (currentMax, point) => math.max(currentMax, point.value),
    );
    final busiestIdx = _busiestIndex;
    final activeIdx = (_selectedIndex != null && _selectedIndex! < bars.length)
        ? _selectedIndex!
        : busiestIdx;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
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
                widget.dateRangeLabel,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          if (activeIdx >= 0) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColorConstants.sandBackground,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorConstants.dividerWarm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 14.r,
                    color: AppColorConstants.primary,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      _barDetailText(activeIdx),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 18.h),
          SizedBox(
            height: 162.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(bars.length, (index) {
                final point = bars[index];
                final isSelected = _selectedIndex == index;
                final ratio = (point.value / maxValue).clamp(0.18, 1.0);
                final barHeight = 100.h * ratio;
                final baseBarColor = switch (point.highlight) {
                  BarHighlight.regular => AppColorConstants.barRegular,
                  BarHighlight.peak => AppColorConstants.primary,
                  BarHighlight.current => AppColorConstants.verifiedGreen,
                };
                final barColor = isSelected
                    ? AppColorConstants.espresso
                    : baseBarColor;
                final labelColor = isSelected
                    ? AppColorConstants.textPrimary
                    : point.highlight == BarHighlight.current
                        ? AppColorConstants.verifiedGreen
                        : point.highlight == BarHighlight.peak
                            ? AppColorConstants.primary
                            : AppColorConstants.textSecondary;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _selectedIndex = isSelected ? null : index;
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${point.value}',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: isSelected ||
                                      point.highlight != BarHighlight.regular
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColorConstants.textPrimary
                                  : AppColorConstants.textSecondary,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(8.r),
                                bottom: Radius.circular(3.r),
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            point.label,
                            maxLines: 1,
                            overflow: TextOverflow.visible,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: isSelected ||
                                      point.highlight == BarHighlight.current
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: labelColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          SizedBox(height: 14.h),
          Divider(height: 1.h, color: AppColorConstants.dividerWarm),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 14.w,
            runSpacing: 6.h,
            children: const [
              _LegendDot(
                color: AppColorConstants.primary,
                label: 'Busiest',
              ),
              _LegendDot(
                color: AppColorConstants.verifiedGreen,
                label: 'Latest',
              ),
              _LegendDot(
                color: AppColorConstants.barRegular,
                label: 'Normal',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.r,
          height: 10.r,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            color: AppColorConstants.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
