import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';

/// Booking card matching the Upcoming / Completed / Cancelled design with date header,
/// Remind me switch, studio thumbnail, Service ID, and dual pill action buttons.
class CustomerBookingCard extends StatelessWidget {
  const CustomerBookingCard({
    super.key,
    required this.booking,
    required this.onToggleRemindMe,
    required this.onCancel,
    required this.onViewReceipt,
    required this.onRebook,
  });

  final CustomerBookingItem booking;
  final ValueChanged<bool> onToggleRemindMe;
  final VoidCallback onCancel;
  final VoidCallback onViewReceipt;
  final VoidCallback onRebook;

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.status == CustomerBookingStatus.upcoming;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppColorConstants.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.dateTimeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              if (isUpcoming) ...[
                SizedBox(width: 8.w),
                Text(
                  'Remind me',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(width: 8.w),
                _RemindMeSwitch(
                  value: booking.remindMe,
                  onChanged: onToggleRemindMe,
                ),
              ] else ...[
                SizedBox(width: 8.w),
                _StatusBadge(status: booking.status),
              ],
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.asset(
                  booking.imageAsset,
                  width: 82.r,
                  height: 82.r,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 82.r,
                    height: 82.r,
                    color: AppColorConstants.secondaryContainer,
                    child: Icon(
                      Icons.storefront_rounded,
                      color: AppColorConstants.primary,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.studioName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15.r,
                          color: AppColorConstants.primary,
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: Text(
                            booking.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          Icons.document_scanner_outlined,
                          size: 15.r,
                          color: AppColorConstants.primary,
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Service ID : ',
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                    color: AppColorConstants.textSecondary,
                                  ),
                                ),
                                TextSpan(
                                  text: booking.serviceId,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.primary,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isUpcoming ? onCancel : onViewReceipt,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    backgroundColor: AppColorConstants.white,
                    side: BorderSide(
                      color: AppColorConstants.primary,
                      width: 1.2.r,
                    ),
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(42.h),
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    textStyle: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(isUpcoming ? 'Cancel' : 'View E-Receipt'),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: isUpcoming ? onViewReceipt : onRebook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(42.h),
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    textStyle: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(isUpcoming ? 'View E-Receipt' : 'Re-Book'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RemindMeSwitch extends StatelessWidget {
  const _RemindMeSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Remind me',
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 42.w,
          height: 24.h,
          padding: EdgeInsets.all(2.5.r),
          decoration: BoxDecoration(
            color: value
                ? AppColorConstants.primary
                : const Color(0xFFD5D7DC),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 19.r,
              height: 19.r,
              decoration: const BoxDecoration(
                color: AppColorConstants.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final CustomerBookingStatus status;

  @override
  Widget build(BuildContext context) {
    final isCompleted = status == CustomerBookingStatus.completed;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColorConstants.verifiedBg
            : AppColorConstants.secondaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        isCompleted ? 'Completed' : 'Cancelled',
        style: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w600,
          color: isCompleted
              ? AppColorConstants.verifiedGreen
              : AppColorConstants.primary,
        ),
      ),
    );
  }
}
