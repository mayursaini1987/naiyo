import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card displaying completed or cancelled bookings with time, barber, price, and edit option.
class HistoryBookingCard extends StatelessWidget {
  const HistoryBookingCard({
    super.key,
    required this.booking,
    this.onEdit,
  });

  final MerchantBooking booking;
  final VoidCallback? onEdit;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.timeLabel,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      booking.customerName,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${booking.serviceName} · ${formatStylistDisplayName(booking.barberName)}',
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                '₹${booking.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.cancelReason ?? '${booking.bookingCode} · Completed',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: booking.cancelReason != null
                        ? AppColorConstants.error
                        : AppColorConstants.verifiedGreen,
                  ),
                ),
              ),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, size: 16.r),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
