import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';

/// Card for a pending consumer booking request with Accept, Reject, and
/// Propose New Time actions for the salon owner.
class BookingRequestCard extends StatelessWidget {
  const BookingRequestCard({
    super.key,
    required this.booking,
    required this.onAccept,
    required this.onReject,
    required this.onProposeNewTime,
  });

  final MerchantBooking booking;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onProposeNewTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: AppColorConstants.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  booking.hasProposedTime
                      ? 'New time proposed'
                      : 'Booking request',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.warning,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                booking.bookingCode,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            booking.timeLabel,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.textSecondary,
            ),
          ),
          SizedBox(height: 4.h),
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
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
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
                '₹${booking.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
          if (booking.hasProposedTime) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColorConstants.secondaryContainer,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Proposed time: ${booking.proposedTimeLabel}',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.primary,
                    ),
                  ),
                  if (booking.merchantNote != null &&
                      booking.merchantNote!.trim().isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      booking.merchantNote!,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                  SizedBox(height: 4.h),
                  Text(
                    'Waiting for the consumer to accept or decline.',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.error,
                    side: BorderSide(color: AppColorConstants.error),
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(40.h),
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    textStyle: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Reject'),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(40.h),
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    textStyle: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onProposeNewTime,
              icon: Icon(Icons.schedule_rounded, size: 16.r),
              label: const Text('Propose New Time'),
              style: TextButton.styleFrom(
                foregroundColor: AppColorConstants.primary,
                minimumSize: Size.fromHeight(38.h),
                textStyle: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
