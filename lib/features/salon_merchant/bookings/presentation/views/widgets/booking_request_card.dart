import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
import 'package:naiyo/features/shared/bookings/presentation/widgets/booking_services_row.dart';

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
    final hasProposal = booking.hasProposedTime;
    final needsStylist = isAnyStylistSelection(booking.barberName);
    final displayStylist = formatStylistDisplayName(booking.barberName);
    final accentColor =
        hasProposal ? AppColorConstants.primary : AppColorConstants.warning;
    final badgeBg = hasProposal
        ? AppColorConstants.secondaryContainer
        : const Color(0xFFFFF3E0);

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: accentColor.withValues(alpha: hasProposal ? 0.5 : 0.35),
          width: hasProposal ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasProposal
                            ? Icons.schedule_send_rounded
                            : Icons.notifications_active_outlined,
                        size: 14.r,
                        color: accentColor,
                      ),
                      SizedBox(width: 5.w),
                      Flexible(
                        child: Text(
                          hasProposal ? 'Reschedule proposed' : 'Booking request',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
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
            booking.customerName,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8.w,
            runSpacing: 4.h,
            children: [
              Text(
                'Stylist: $displayStylist',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: needsStylist ? FontWeight.w600 : FontWeight.w400,
                  color: needsStylist
                      ? AppColorConstants.warning
                      : AppColorConstants.textSecondary,
                ),
              ),
              if (needsStylist)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    'Assign required',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.warning,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColorConstants.surface,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: AppColorConstants.border.withValues(alpha: 0.6),
              ),
            ),
            child: Column(
              children: [
                BookingServicesRow(
                  serviceName: booking.serviceName,
                  serviceCategory: booking.serviceCategory,
                  bookingCode: booking.bookingCode,
                ),
                SizedBox(height: 6.h),
                _RequestDetailRow(
                  label: hasProposal ? 'Original Date & Time' : 'Date & Time',
                  value: booking.timeLabel,
                ),
                SizedBox(height: 6.h),
                _RequestDetailRow(
                  label: 'Total Amount',
                  value: '₹${booking.price.toStringAsFixed(0)}',
                  emphasizeValue: true,
                ),
              ],
            ),
          ),
          if (hasProposal) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColorConstants.secondaryContainer,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColorConstants.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.event_repeat_rounded,
                        size: 16.r,
                        color: AppColorConstants.primary,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          'New schedule proposed',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Proposed slot: ${booking.proposedTimeLabel}',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  if (booking.merchantNote != null &&
                      booking.merchantNote!.trim().isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Note: ${booking.merchantNote!}',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                  SizedBox(height: 6.h),
                  Text(
                    'Awaiting response from ${booking.customerName} to accept or decline.',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w500,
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
          if (hasProposal) ...[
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
                    child: const Text('Cancel Request'),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onProposeNewTime,
                    icon: Icon(Icons.edit_calendar_rounded, size: 16.r),
                    label: const Text('Update Proposal'),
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
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onAccept,
                style: TextButton.styleFrom(
                  foregroundColor: AppColorConstants.primary,
                  minimumSize: Size.fromHeight(36.h),
                  textStyle: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(
                  needsStylist
                      ? 'Assign & Accept Original Time'
                      : 'Accept Original Time Instead',
                ),
              ),
            ),
          ] else ...[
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
                    child: Text(needsStylist ? 'Assign & Accept' : 'Accept'),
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
        ],
      ),
    );
  }
}

class _RequestDetailRow extends StatelessWidget {
  const _RequestDetailRow({
    required this.label,
    required this.value,
    this.emphasizeValue = false,
  });

  final String label;
  final String value;
  final bool emphasizeValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            color: AppColorConstants.textSecondary,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: emphasizeValue ? FontWeight.w700 : FontWeight.w600,
              color: emphasizeValue
                  ? AppColorConstants.primary
                  : AppColorConstants.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
