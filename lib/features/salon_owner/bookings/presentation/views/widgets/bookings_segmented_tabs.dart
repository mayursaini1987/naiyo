import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking_status.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Segmented pill tab selector for Upcoming, History, and Cancelled bookings.
class BookingsSegmentedTabs extends StatelessWidget {
  const BookingsSegmentedTabs({
    super.key,
    required this.selectedTab,
    required this.upcomingCount,
    required this.onSelect,
  });

  final OwnerBookingsTab selectedTab;
  final int upcomingCount;
  final ValueChanged<OwnerBookingsTab> onSelect;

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
        children: OwnerBookingsTab.values.map((tab) {
          final isSelected = tab == selectedTab;
          final label = switch (tab) {
            OwnerBookingsTab.upcoming => 'Upcoming ($upcomingCount)',
            OwnerBookingsTab.history => 'History',
            OwnerBookingsTab.cancelled => 'Cancelled',
          };

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(24.r),
              onTap: () => onSelect(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(vertical: 11.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColorConstants.primary : AppColorConstants.transparent,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColorConstants.white : AppColorConstants.textSecondary,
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
