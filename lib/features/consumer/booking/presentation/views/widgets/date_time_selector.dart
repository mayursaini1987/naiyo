import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_date_option.dart';

/// Date pill row and 2-column time slot grid for the Book Appointment screen.
class DateTimeSelector extends StatelessWidget {
  const DateTimeSelector({
    super.key,
    required this.dates,
    required this.selectedDate,
    required this.timeSlots,
    required this.selectedTimeSlot,
    required this.onSelectDate,
    required this.onSelectTimeSlot,
  });

  final List<BookingDateOption> dates;
  final BookingDateOption? selectedDate;
  final List<String> timeSlots;
  final String? selectedTimeSlot;
  final ValueChanged<BookingDateOption> onSelectDate;
  final ValueChanged<String> onSelectTimeSlot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Date',
          style: TextStyle(
            fontSize: AppFontSizes.heading.sp,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: dates.asMap().entries.map((entry) {
              final index = entry.key;
              final date = entry.value;
              final isSelected = date.id == selectedDate?.id;
              return Padding(
                padding: EdgeInsets.only(
                  right: index == dates.length - 1 ? 0 : 10.w,
                ),
                child: _SelectablePill(
                  label: date.chipLabel,
                  isSelected: isSelected,
                  padding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 10.h,
                  ),
                  onTap: () => onSelectDate(date),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 22.h),
        Text(
          'Select Time',
          style: TextStyle(
            fontSize: AppFontSizes.heading.sp,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        for (var i = 0; i < timeSlots.length; i += 2) ...[
          if (i > 0) SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _SelectablePill(
                  label: timeSlots[i],
                  isSelected: timeSlots[i] == selectedTimeSlot,
                  padding: EdgeInsets.symmetric(vertical: 13.h),
                  onTap: () => onSelectTimeSlot(timeSlots[i]),
                ),
              ),
              SizedBox(width: 12.w),
              if (i + 1 < timeSlots.length)
                Expanded(
                  child: _SelectablePill(
                    label: timeSlots[i + 1],
                    isSelected: timeSlots[i + 1] == selectedTimeSlot,
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    onTap: () => onSelectTimeSlot(timeSlots[i + 1]),
                  ),
                )
              else
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ],
      ],
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.isSelected,
    required this.padding,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final EdgeInsetsGeometry padding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.transparent,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: padding,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColorConstants.primary
                : AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSelected
                  ? AppColorConstants.primary
                  : AppColorConstants.border,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColorConstants.primary.withValues(alpha: 0.22),
                      blurRadius: 8.r,
                      offset: Offset(0, 3.h),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? AppColorConstants.white
                  : AppColorConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
