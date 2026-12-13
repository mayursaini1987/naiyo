import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/data/models/customer_booking_item.dart';

/// Underline tab bar switching between Upcoming, Completed, and Cancelled bookings.
class BookingsUnderlineTabs extends StatelessWidget {
  const BookingsUnderlineTabs({
    super.key,
    required this.selectedTab,
    required this.onSelect,
  });

  final CustomerBookingStatus selectedTab;
  final ValueChanged<CustomerBookingStatus> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              _TabItem(
                label: 'Upcoming',
                isSelected: selectedTab == CustomerBookingStatus.upcoming,
                onTap: () => onSelect(CustomerBookingStatus.upcoming),
              ),
              _TabItem(
                label: 'Completed',
                isSelected: selectedTab == CustomerBookingStatus.completed,
                onTap: () => onSelect(CustomerBookingStatus.completed),
              ),
              _TabItem(
                label: 'Cancelled',
                isSelected: selectedTab == CustomerBookingStatus.cancelled,
                onTap: () => onSelect(CustomerBookingStatus.cancelled),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: AppColorConstants.border),
      ],
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppColorConstants.primary
                      : AppColorConstants.textSecondary,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: 3.h,
              margin: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColorConstants.primary
                    : AppColorConstants.transparent,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(3.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
