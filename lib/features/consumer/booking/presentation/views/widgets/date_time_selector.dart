import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';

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
    this.slotOptions = const [],
    this.isLoadingSlots = false,
    this.nextAvailableSlotLabel,
  });

  final List<BookingDateOption> dates;
  final BookingDateOption? selectedDate;
  final List<String> timeSlots;
  final String? selectedTimeSlot;
  final ValueChanged<BookingDateOption> onSelectDate;
  final ValueChanged<String> onSelectTimeSlot;
  final List<BookingTimeSlotOption> slotOptions;
  final bool isLoadingSlots;
  final String? nextAvailableSlotLabel;

  BookingTimeSlotOption? _findSlotOption(String time) {
    for (final option in slotOptions) {
      if (option.time == time) return option;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final visibleSlots = timeSlots.where((slot) {
      final option = _findSlotOption(slot);
      return option == null || !option.isPast;
    }).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Select Date',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            if (nextAvailableSlotLabel != null &&
                nextAvailableSlotLabel!.isNotEmpty) ...[
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Next: $nextAvailableSlotLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.primary,
                  ),
                ),
              ),
            ],
          ],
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
              final isUnavailable = date.isBlocked ||
                  (date.availableSlotsCount != null &&
                      date.availableSlotsCount == 0);
              final subtitle = date.isBlocked
                  ? 'Blocked'
                  : (date.availableSlotsCount != null
                      ? (date.availableSlotsCount == 0
                          ? 'Full'
                          : '${date.availableSlotsCount} open')
                      : null);
              return Padding(
                padding: EdgeInsets.only(
                  right: index == dates.length - 1 ? 0 : 10.w,
                ),
                child: _SelectablePill(
                  label: date.chipLabel,
                  subtitle: subtitle,
                  isSelected: isSelected,
                  isDisabled: isUnavailable,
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
        Row(
          children: [
            Text(
              'Select Time',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            if (isLoadingSlots) ...[
              SizedBox(width: 10.w),
              SizedBox(
                width: 14.r,
                height: 14.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColorConstants.primary,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 12.h),
        if (visibleSlots.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Text(
              'No available slots for this date. Please choose another date.',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
          ),
        for (var i = 0; i < visibleSlots.length; i += 2) ...[
          if (i > 0) SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _buildTimeSlotPill(visibleSlots[i]),
              ),
              SizedBox(width: 12.w),
              if (i + 1 < visibleSlots.length)
                Expanded(
                  child: _buildTimeSlotPill(visibleSlots[i + 1]),
                )
              else
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTimeSlotPill(String slot) {
    final option = _findSlotOption(slot);
    final isDisabled = option != null && !option.isAvailable;
    final subtitle = option == null || option.isAvailable
        ? null
        : option.isBlocked
            ? 'Blocked'
            : option.isPast
                ? 'Past'
                : 'Booked';
    return _SelectablePill(
      label: slot,
      subtitle: subtitle,
      isSelected: slot == selectedTimeSlot && !isDisabled,
      isDisabled: isDisabled,
      padding: EdgeInsets.symmetric(vertical: 12.h),
      onTap: isDisabled ? null : () => onSelectTimeSlot(slot),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.isSelected,
    required this.padding,
    required this.onTap,
    this.subtitle,
    this.isDisabled = false,
  });

  final String label;
  final String? subtitle;
  final bool isSelected;
  final bool isDisabled;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColorConstants.primary
        : isDisabled
            ? AppColorConstants.border.withValues(alpha: 0.35)
            : AppColorConstants.cardSurface;
    final borderColor = isSelected
        ? AppColorConstants.primary
        : AppColorConstants.border;
    final textColor = isSelected
        ? AppColorConstants.white
        : isDisabled
            ? AppColorConstants.textSecondary
            : AppColorConstants.textPrimary;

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
            color: bgColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: borderColor),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: textColor,
                  decoration: isDisabled ? TextDecoration.lineThrough : null,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: (AppFontSizes.caption - 1).sp,
                    fontWeight: FontWeight.w500,
                    color: isSelected
                        ? AppColorConstants.white.withValues(alpha: 0.85)
                        : AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
