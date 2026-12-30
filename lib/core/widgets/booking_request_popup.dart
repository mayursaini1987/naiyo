import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/booking_request_overlay_service.dart';
import 'package:naiyo/features/shared/bookings/presentation/widgets/booking_services_row.dart';

/// Modal popup card showing a new booking request with all booking details and
/// required action buttons (Accept / Assign & Accept, Reject, Propose New Time).
///
/// Displayed directly when Display Over Other Apps permission is granted, or
/// after tapping the notification in the tray when the permission is denied.
class BookingRequestPopup extends StatelessWidget {
  const BookingRequestPopup({
    super.key,
    required this.payload,
    required this.onAccept,
    required this.onReject,
    required this.onProposeNewTime,
    required this.onDismiss,
    this.showOverlayPermissionHint = false,
    this.onEnableOverlayPermission,
  });

  final BookingRequestNotificationPayload payload;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onProposeNewTime;
  final VoidCallback onDismiss;
  final bool showOverlayPermissionHint;
  final VoidCallback? onEnableOverlayPermission;

  @override
  Widget build(BuildContext context) {
    final needsStylist = payload.needsStylistAssignment;

    return Dialog(
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420.w,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 16.h),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_active_rounded,
                              size: 14.r,
                              color: AppColorConstants.warning,
                            ),
                            SizedBox(width: 5.w),
                            Flexible(
                              child: Text(
                                'New booking request',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorConstants.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      payload.bookingCode,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    IconButton(
                      onPressed: onDismiss,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(
                        minWidth: 28.w,
                        minHeight: 28.w,
                      ),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColorConstants.textSecondary,
                        size: 20.sp,
                      ),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  payload.customerName,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8.w,
                  runSpacing: 4.h,
                  children: [
                    Text(
                      'Stylist: ${payload.displayStylist}',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: needsStylist
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: needsStylist
                            ? AppColorConstants.warning
                            : AppColorConstants.textSecondary,
                      ),
                    ),
                    if (needsStylist)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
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
                SizedBox(height: 14.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.sandBackground,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColorConstants.border.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Column(
                    children: [
                      BookingServicesRow(
                        leadingIcon: Icons.content_cut_rounded,
                        serviceName: payload.serviceName,
                        serviceCategory: payload.serviceCategory,
                        bookingCode: payload.bookingCode,
                        valueStyle: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Divider(
                          height: 1.h,
                          color: AppColorConstants.dividerWarm,
                        ),
                      ),
                      _PopupDetailRow(
                        icon: Icons.schedule_rounded,
                        label: 'Date & Time',
                        value: payload.displayTimeLabel,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Divider(
                          height: 1.h,
                          color: AppColorConstants.dividerWarm,
                        ),
                      ),
                      _PopupDetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Total Amount',
                        value: payload.formattedPrice,
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
                if (showOverlayPermissionHint &&
                    onEnableOverlayPermission != null) ...[
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.creamBadge,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColorConstants.dividerSand),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          size: 16.sp,
                          color: AppColorConstants.primary,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Allow "Display Over Other Apps" to open this card automatically.',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColorConstants.espresso,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onEnableOverlayPermission,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColorConstants.primary,
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Allow',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColorConstants.error,
                          side: const BorderSide(
                            color: AppColorConstants.error,
                          ),
                          shape: const StadiumBorder(),
                          minimumSize: Size.fromHeight(44.h),
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          textStyle: TextStyle(
                            fontSize: AppFontSizes.body.sp,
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
                          minimumSize: Size.fromHeight(44.h),
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          textStyle: TextStyle(
                            fontSize: AppFontSizes.body.sp,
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
            ),
          ),
        ),
      ),
    );
  }
}

class _PopupDetailRow extends StatelessWidget {
  const _PopupDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.h),
          child: Icon(
            icon,
            size: 16.sp,
            color: AppColorConstants.primary,
          ),
        ),
        SizedBox(width: 8.w),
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
              fontWeight: FontWeight.w700,
              color: emphasize
                  ? AppColorConstants.primary
                  : AppColorConstants.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
