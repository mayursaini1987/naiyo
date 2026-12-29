import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
import 'package:naiyo/features/shared/bookings/presentation/widgets/booking_services_row.dart';

/// Booking card matching the Pending / Time Proposed / Upcoming / Completed /
/// Cancelled states with date header, Remind me switch, studio thumbnail,
/// Service ID, proposed time banner, and status-specific action buttons.
class CustomerBookingCard extends StatelessWidget {
  const CustomerBookingCard({
    super.key,
    required this.booking,
    required this.onToggleRemindMe,
    required this.onCancel,
    required this.onViewReceipt,
    required this.onRebook,
    this.onAcceptProposal,
    this.onDeclineProposal,
    this.onDirections,
    this.onPayNow,
  });

  final CustomerBookingItem booking;
  final ValueChanged<bool> onToggleRemindMe;
  final VoidCallback onCancel;
  final VoidCallback onViewReceipt;
  final VoidCallback onRebook;
  final VoidCallback? onAcceptProposal;
  final VoidCallback? onDeclineProposal;
  final VoidCallback? onDirections;
  final VoidCallback? onPayNow;

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.status == CustomerBookingStatus.upcoming;
    final needsPayment = booking.needsPayment;
    final isPending = booking.status == CustomerBookingStatus.pending;
    final isTimeProposed = booking.status == CustomerBookingStatus.timeProposed;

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
              if (isUpcoming && !needsPayment) ...[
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
              ] else if (needsPayment) ...[
                SizedBox(width: 8.w),
                const _PaymentDueBadge(),
              ] else ...[
                SizedBox(width: 8.w),
                _StatusBadge(status: booking.status),
              ],
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1.h, color: AppColorConstants.border),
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
                        if (onDirections != null) ...[
                          SizedBox(width: 6.w),
                          InkWell(
                            onTap: onDirections,
                            borderRadius: BorderRadius.circular(10.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 2.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.directions_outlined,
                                    size: 14.r,
                                    color: AppColorConstants.primary,
                                  ),
                                  SizedBox(width: 3.w),
                                  Text(
                                    'Directions',
                                    style: TextStyle(
                                      fontSize: AppFontSizes.caption.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColorConstants.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
          SizedBox(height: 12.h),
          _BookingRequestSummary(booking: booking),
          if (isTimeProposed && booking.hasProposedTime) ...[
            SizedBox(height: 12.h),
            Container(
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
                        Icons.schedule_rounded,
                        size: 16.r,
                        color: AppColorConstants.primary,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          'New time offered: ${booking.proposedTimeLabel}',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.primary,
                          ),
                        ),
                      ),
                    ],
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
                    'Accept the new timing to confirm your booking, or decline it.',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (needsPayment) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColorConstants.secondaryContainer,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColorConstants.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 16.r,
                    color: AppColorConstants.primary,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Booking confirmed by the salon! Complete payment to lock in your slot and unlock your Chair Sync Pass.',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (isPending) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.hourglass_top_rounded,
                    size: 16.r,
                    color: AppColorConstants.warning,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Waiting for the salon owner to accept, reject, or propose a new time.',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if ((booking.status == CustomerBookingStatus.cancelled ||
                  booking.status == CustomerBookingStatus.noShow) &&
              booking.cancelReason != null &&
              booking.cancelReason!.trim().isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              booking.cancelReason!,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          SizedBox(height: 16.h),
          if (isTimeProposed)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDeclineProposal ?? onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColorConstants.error,
                      backgroundColor: AppColorConstants.white,
                      side: BorderSide(
                        color: AppColorConstants.error,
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
                    child: const Text('Decline'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAcceptProposal,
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
                    child: const Text('Accept New Time'),
                  ),
                ),
              ],
            )
          else if (isPending)
            OutlinedButton(
              onPressed: onCancel,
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
              child: const Text('Cancel Request'),
            )
          else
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
                    onPressed: isUpcoming
                        ? (needsPayment ? onPayNow : onViewReceipt)
                        : onRebook,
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
                    child: Text(
                      isUpcoming
                          ? (needsPayment
                              ? 'Pay ₹${booking.totalAmount.toStringAsFixed(booking.totalAmount % 1 == 0 ? 0 : 2)}'
                              : 'View E-Receipt')
                          : 'Re-Book',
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

class _BookingRequestSummary extends StatelessWidget {
  const _BookingRequestSummary({required this.booking});

  final CustomerBookingItem booking;

  @override
  Widget build(BuildContext context) {
    final isPendingOrProposal = booking.isPendingApproval;
    final dateAndTime = booking.dateTimeLabel.trim().isNotEmpty
        ? booking.dateTimeLabel
        : [booking.dateLabel, booking.timeSlot]
            .where((s) => s.trim().isNotEmpty)
            .join(' - ');
    final amountLabel = isPendingOrProposal
        ? 'Estimated Total'
        : (booking.needsPayment ? 'Amount Due' : 'Total Amount');

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColorConstants.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColorConstants.border.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        children: [
          BookingServicesRow(
            serviceName: booking.serviceName,
            serviceCategory: booking.serviceCategory,
            bookingCode: booking.serviceId,
          ),
          SizedBox(height: 6.h),
          _SummaryRow(
            label: 'Stylist',
            value: formatStylistDisplayName(booking.barberName),
          ),
          if (dateAndTime.isNotEmpty) ...[
            SizedBox(height: 6.h),
            _SummaryRow(label: 'Date & Time', value: dateAndTime),
          ],
          SizedBox(height: 6.h),
          _SummaryRow(
            label: amountLabel,
            value: '₹${booking.totalAmount.toStringAsFixed(0)}',
            emphasizeValue: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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

class _PaymentDueBadge extends StatelessWidget {
  const _PaymentDueBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColorConstants.secondaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        'Payment Due',
        style: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w600,
          color: AppColorConstants.primary,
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
    final (label, bgColor, fgColor) = switch (status) {
      CustomerBookingStatus.pending => (
        'Pending',
        const Color(0xFFFFF3E0),
        AppColorConstants.warning,
      ),
      CustomerBookingStatus.timeProposed => (
        'Time Offered',
        AppColorConstants.secondaryContainer,
        AppColorConstants.primary,
      ),
      CustomerBookingStatus.completed => (
        'Completed',
        AppColorConstants.verifiedBg,
        AppColorConstants.verifiedGreen,
      ),
      CustomerBookingStatus.cancelled => (
        'Cancelled',
        AppColorConstants.secondaryContainer,
        AppColorConstants.primary,
      ),
      CustomerBookingStatus.noShow => (
        'No-Show',
        AppColorConstants.error.withValues(alpha: 0.12),
        AppColorConstants.error,
      ),
      CustomerBookingStatus.upcoming => (
        'Upcoming',
        AppColorConstants.verifiedBg,
        AppColorConstants.verifiedGreen,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w600,
          color: fgColor,
        ),
      ),
    );
  }
}
