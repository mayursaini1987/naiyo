import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_date_option.dart';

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
        const Text(
          'Select Date',
          style: TextStyle(
            fontSize: AppFontSizes.heading,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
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
                  right: index == dates.length - 1 ? 0 : 10,
                ),
                child: _SelectablePill(
                  label: date.chipLabel,
                  isSelected: isSelected,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  onTap: () => onSelectDate(date),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Select Time',
          style: TextStyle(
            fontSize: AppFontSizes.heading,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < timeSlots.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SelectablePill(
                  label: timeSlots[i],
                  isSelected: timeSlots[i] == selectedTimeSlot,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  onTap: () => onSelectTimeSlot(timeSlots[i]),
                ),
              ),
              const SizedBox(width: 12),
              if (i + 1 < timeSlots.length)
                Expanded(
                  child: _SelectablePill(
                    label: timeSlots[i + 1],
                    isSelected: timeSlots[i + 1] == selectedTimeSlot,
                    padding: const EdgeInsets.symmetric(vertical: 13),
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
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: padding,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColorConstants.primary
                : AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColorConstants.primary
                  : AppColorConstants.border,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColorConstants.primary.withValues(alpha: 0.22),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.body,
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
