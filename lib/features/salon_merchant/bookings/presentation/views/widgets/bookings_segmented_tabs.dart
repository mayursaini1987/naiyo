import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Segmented pill tab selector for Upcoming, Requests, History, and Cancelled bookings.
class BookingsSegmentedTabs extends StatelessWidget {
  const BookingsSegmentedTabs({
    super.key,
    required this.selectedTab,
    required this.upcomingCount,
    required this.onSelect,
    this.requestsCount = 0,
  });

  final MerchantBookingsTab selectedTab;
  final int upcomingCount;
  final int requestsCount;
  final ValueChanged<MerchantBookingsTab> onSelect;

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
        children: MerchantBookingsTab.values.map((tab) {
          final isSelected = tab == selectedTab;
          final baseLabel = switch (tab) {
            MerchantBookingsTab.upcoming => 'Upcoming',
            MerchantBookingsTab.requests => 'Requests',
            MerchantBookingsTab.history => 'History',
            MerchantBookingsTab.cancelled => 'Cancelled',
          };
          final count = switch (tab) {
            MerchantBookingsTab.upcoming => upcomingCount,
            MerchantBookingsTab.requests => requestsCount,
            MerchantBookingsTab.history || MerchantBookingsTab.cancelled => 0,
          };
          // Hide zero counts to keep the tabs uncluttered.
          final label = count > 0
              ? '$baseLabel (${count > 99 ? '99+' : count})'
              : baseLabel;

          return Expanded(
            // Size segments in proportion to their label so long labels keep
            // comfortable padding instead of being scaled down unevenly.
            flex: label.length + 2,
            child: Semantics(
              button: true,
              selected: isSelected,
              child: InkWell(
                borderRadius: BorderRadius.circular(24.r),
                onTap: () => onSelect(tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColorConstants.primary
                        : AppColorConstants.transparent,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColorConstants.white
                            : AppColorConstants.textSecondary,
                      ),
                    ),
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
