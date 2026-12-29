import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card for an upcoming arrival with Prepaid status and Scan Chair QR CTA.
class UpcomingBookingCard extends StatelessWidget {
  const UpcomingBookingCard({
    super.key,
    required this.booking,
    required this.isPrimaryCta,
    required this.onScanChairQr,
    this.onCancel,
    this.onNoShow,
  });

  final MerchantBooking booking;
  final bool isPrimaryCta;
  final VoidCallback onScanChairQr;
  final VoidCallback? onCancel;
  final VoidCallback? onNoShow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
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
          SizedBox(height: 14.h),
          Divider(height: 1.h, color: AppColorConstants.border),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.isPrepaid
                      ? 'Prepaid · Confirmed'
                      : 'Confirmed · Payment Due',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: booking.isPrepaid
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.warning,
                  ),
                ),
              ),
              if (booking.isQrScanned)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 13.r,
                        color: AppColorConstants.verifiedGreen,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'QR Scanned',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (onCancel != null)
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColorConstants.textSecondary,
                    minimumSize: Size(0, 36.h),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              if (booking.canMarkNoShow && onNoShow != null)
                OutlinedButton(
                  onPressed: onNoShow,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.error,
                    side: const BorderSide(color: AppColorConstants.error),
                    minimumSize: Size(0, 36.h),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    textStyle: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('No-Show'),
                ),
              ElevatedButton.icon(
                onPressed: onScanChairQr,
                icon: Icon(Icons.qr_code_scanner_rounded, size: 16.r),
                label: const Text('Scan Chair QR'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPrimaryCta
                      ? AppColorConstants.primary
                      : AppColorConstants.secondaryContainer,
                  foregroundColor: isPrimaryCta
                      ? AppColorConstants.white
                      : AppColorConstants.primary,
                  minimumSize: Size(0, 38.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  textStyle: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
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
