import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Green-bordered live session card showing active chair timer and Scan to End CTA.
class LiveChairBookingCard extends StatelessWidget {
  const LiveChairBookingCard({
    super.key,
    required this.booking,
    required this.onScanToEnd,
  });

  final MerchantBooking booking;
  final VoidCallback onScanToEnd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.verifiedGreen, width: 1.5.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7.r,
                        height: 7.r,
                        decoration: const BoxDecoration(
                          color: AppColorConstants.verifiedGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          '${booking.chairLabel ?? 'Chair 01'} · Live',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '${booking.formattedRemaining}  /  ${booking.totalMinutes}m',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.verifiedGreen,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.customerName,
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      '${booking.serviceName} · ${booking.barberName}',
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
                '\$${booking.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.bookingCode,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onScanToEnd,
                icon: Icon(Icons.qr_code_scanner_rounded, size: 16.r),
                label: const Text('Scan to End'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.secondaryContainer,
                  foregroundColor: AppColorConstants.primary,
                  minimumSize: Size(0, 38.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  textStyle: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
