import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card with ON/OFF toggle controlling whether the studio is accepting bookings.
class StudioAvailabilityCard extends StatelessWidget {
  const StudioAvailabilityCard({
    super.key,
    required this.isAcceptingBookings,
    required this.activeChairsCount,
    required this.nextSlot,
    required this.onToggle,
  });

  final bool isAcceptingBookings;
  final int activeChairsCount;
  final String nextSlot;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAcceptingBookings ? 'Studio Online' : 'Studio Offline',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: isAcceptingBookings
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  isAcceptingBookings
                      ? 'Accepting Bookings'
                      : 'Bookings Paused',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  isAcceptingBookings
                      ? '$activeChairsCount chairs active · Next slot $nextSlot'
                      : 'Toggle on to receive new bookings',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Semantics(
            toggled: isAcceptingBookings,
            button: true,
            label: 'Toggle studio availability',
            child: GestureDetector(
              key: const Key('studio_availability_toggle'),
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56.w,
                height: 32.h,
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  color: isAcceptingBookings
                      ? AppColorConstants.verifiedGreen
                      : AppColorConstants.border,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: isAcceptingBookings
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 26.r,
                    height: 26.r,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
