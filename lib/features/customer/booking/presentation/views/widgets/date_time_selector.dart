import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Date and time slot selector pills for Section 2 of the booking flow.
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
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: dates.map((date) {
              final isSelected = date.id == selectedDate?.id;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => onSelectDate(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? 16 : 28,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColorConstants.primary
                          : AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isSelected
                            ? AppColorConstants.primary
                            : AppColorConstants.border,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          date.topLabel,
                          style: TextStyle(
                            fontSize: AppFontSizes.micro,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColorConstants.white70
                                : AppColorConstants.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          date.dateLabel,
                          style: TextStyle(
                            fontSize: AppFontSizes.label,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColorConstants.white
                                : AppColorConstants.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: timeSlots.asMap().entries.map((entry) {
            final index = entry.key;
            final slot = entry.value;
            final isSelected = slot == selectedTimeSlot;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == timeSlots.length - 1 ? 0 : 10,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => onSelectTimeSlot(slot),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColorConstants.primary
                          : AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? AppColorConstants.primary
                            : AppColorConstants.border,
                      ),
                    ),
                    child: Text(
                      slot,
                      style: TextStyle(
                        fontSize: AppFontSizes.label,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColorConstants.white
                            : AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
