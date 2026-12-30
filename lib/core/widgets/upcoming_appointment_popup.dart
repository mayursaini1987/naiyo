import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/arrival_date_time_utils.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';

/// Normalized appointment payload displayed inside [UpcomingAppointmentPopup].
class UpcomingAppointmentDetails {
  const UpcomingAppointmentDetails({
    required this.id,
    required this.bookingCode,
    required this.isMerchant,
    required this.scheduledAt,
    required this.serviceName,
    required this.barberName,
    required this.totalAmount,
    required this.isPaid,
    this.studioName,
    this.customerName,
    this.serviceCategory,
    this.dateLabel,
    this.timeSlot,
    this.durationMinutes,
    this.address,
    this.chairLabel,
    this.paymentMethod,
  });

  final String id;
  final String bookingCode;
  final bool isMerchant;
  final DateTime scheduledAt;
  final String serviceName;
  final String barberName;
  final double totalAmount;
  final bool isPaid;
  final String? studioName;
  final String? customerName;
  final String? serviceCategory;
  final String? dateLabel;
  final String? timeSlot;
  final int? durationMinutes;
  final String? address;
  final String? chairLabel;
  final String? paymentMethod;

  String get reminderKey =>
      '${isMerchant ? 'merchant' : 'consumer'}:$id:${scheduledAt.toUtc().toIso8601String()}';

  String get displayCode {
    final trimmed = bookingCode.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.startsWith('#') ? trimmed : '#$trimmed';
  }

  String get displayDate {
    final raw = dateLabel?.trim() ?? '';
    if (raw.isNotEmpty) return raw;
    return formatArrivalDate(scheduledAt);
  }

  String get displayTime {
    final raw = timeSlot?.trim() ?? '';
    if (raw.isNotEmpty) return raw;
    return formatArrivalTime(scheduledAt);
  }

  int minutesRemaining([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final diffSeconds = scheduledAt.difference(ref).inSeconds;
    if (diffSeconds <= 0) return 0;
    return (diffSeconds / 60).ceil();
  }

  factory UpcomingAppointmentDetails.fromCustomerBooking(
    CustomerBookingItem item,
    DateTime scheduledAt,
  ) {
    return UpcomingAppointmentDetails(
      id: item.id,
      bookingCode: item.serviceId,
      isMerchant: false,
      scheduledAt: scheduledAt,
      studioName: item.studioName,
      serviceName: item.serviceName,
      serviceCategory: item.serviceCategory,
      barberName: item.barberName,
      dateLabel: item.dateLabel,
      timeSlot: item.timeSlot,
      durationMinutes: item.totalMinutes,
      address: item.address,
      totalAmount: item.totalAmount,
      isPaid: item.isPaid,
      paymentMethod: item.paymentMethod,
    );
  }

  factory UpcomingAppointmentDetails.fromMerchantBooking(
    MerchantBooking item,
    DateTime scheduledAt,
  ) {
    return UpcomingAppointmentDetails(
      id: item.id,
      bookingCode: item.bookingCode,
      isMerchant: true,
      scheduledAt: scheduledAt,
      customerName: item.customerName,
      serviceName: item.serviceName,
      serviceCategory: item.serviceCategory,
      barberName: item.barberName,
      dateLabel: item.dateLabel,
      timeSlot: item.timeSlot,
      durationMinutes: item.totalMinutes > 0 ? item.totalMinutes : null,
      chairLabel: item.chairLabel,
      totalAmount: item.price,
      isPaid: item.isPrepaid,
    );
  }

  /// Parses an FCM / local notification payload sent by the server-side
  /// 15-minute booking reminder trigger.
  static UpcomingAppointmentDetails? fromPushData(
    Map<String, dynamic> data, {
    bool? isMerchantFallback,
    DateTime? referenceTime,
  }) {
    String str(List<String> keys) {
      for (final key in keys) {
        final raw = data[key];
        if (raw != null) {
          final trimmed = raw.toString().trim();
          if (trimmed.isNotEmpty) return trimmed;
        }
      }
      return '';
    }

    final id = str(const ['bookingId', 'booking_id', 'id']);
    final bookingCode = str(const ['bookingCode', 'booking_code', 'code']);
    if (id.isEmpty && bookingCode.isEmpty) return null;

    final roleStr = str(const ['role']).toLowerCase();
    final isMerchant = roleStr == 'merchant'
        ? true
        : (roleStr == 'consumer' ? false : (isMerchantFallback ?? false));

    final rawScheduledAt = str(const ['scheduledAt', 'scheduled_at']);
    DateTime? scheduledAt = rawScheduledAt.isNotEmpty
        ? DateTime.tryParse(rawScheduledAt)?.toLocal()
        : null;
    if (scheduledAt == null) {
      final minsRaw = str(const ['minutesRemaining', 'minutes_remaining']);
      final mins = int.tryParse(minsRaw);
      final ref = referenceTime ?? DateTime.now();
      scheduledAt = mins != null && mins > 0
          ? ref.add(Duration(minutes: mins))
          : ref.add(const Duration(minutes: 15));
    }

    final amountRaw = str(const ['totalAmount', 'price', 'amount']);
    final totalAmount = double.tryParse(amountRaw) ?? 0.0;

    final paidRaw = str(const ['isPaid', 'isPrepaid', 'is_paid', 'is_prepaid'])
        .toLowerCase();
    final isPaid = paidRaw == '1' || paidRaw == 'true' || paidRaw == 'yes';

    final durationRaw = str(const ['durationMinutes', 'totalMinutes']);
    final durationMinutes = int.tryParse(durationRaw);

    final serviceCategory = str(const ['serviceCategory', 'service_category']);
    final studioName = str(const ['studioName', 'studio_name']);
    final customerName = str(const ['customerName', 'customer_name']);
    final dateLabel = str(const ['dateLabel', 'date_label']);
    final timeSlot = str(const ['timeSlot', 'time_slot']);
    final address = str(const ['address']);
    final chairLabel = str(const ['chairLabel', 'chair_label']);
    final paymentMethod = str(const ['paymentMethod', 'payment_method']);

    return UpcomingAppointmentDetails(
      id: id.isNotEmpty ? id : bookingCode,
      bookingCode: bookingCode.isNotEmpty ? bookingCode : id,
      isMerchant: isMerchant,
      scheduledAt: scheduledAt,
      studioName: studioName.isNotEmpty ? studioName : null,
      customerName: customerName.isNotEmpty ? customerName : null,
      serviceName: str(const ['serviceName', 'service_name']),
      serviceCategory: serviceCategory.isNotEmpty ? serviceCategory : null,
      barberName: str(const ['barberName', 'barber_name']),
      dateLabel: dateLabel.isNotEmpty ? dateLabel : null,
      timeSlot: timeSlot.isNotEmpty ? timeSlot : null,
      durationMinutes: (durationMinutes != null && durationMinutes > 0)
          ? durationMinutes
          : null,
      address: address.isNotEmpty ? address : null,
      chairLabel: chairLabel.isNotEmpty ? chairLabel : null,
      totalAmount: totalAmount,
      isPaid: isPaid,
      paymentMethod: paymentMethod.isNotEmpty ? paymentMethod : null,
    );
  }

  /// Serializes this appointment into a payload compatible with [fromPushData]
  /// and `PushNotificationService` reminder tap handling.
  Map<String, dynamic> toPushData() {
    return <String, dynamic>{
      'event': 'booking_reminder_15m',
      'role': isMerchant ? 'merchant' : 'consumer',
      'bookingId': id,
      'bookingCode': bookingCode,
      'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      if (studioName != null && studioName!.trim().isNotEmpty)
        'studioName': studioName!.trim(),
      if (customerName != null && customerName!.trim().isNotEmpty)
        'customerName': customerName!.trim(),
      'serviceName': serviceName,
      if (serviceCategory != null && serviceCategory!.trim().isNotEmpty)
        'serviceCategory': serviceCategory!.trim(),
      'barberName': barberName,
      if (dateLabel != null && dateLabel!.trim().isNotEmpty)
        'dateLabel': dateLabel!.trim(),
      if (timeSlot != null && timeSlot!.trim().isNotEmpty)
        'timeSlot': timeSlot!.trim(),
      if (durationMinutes != null && durationMinutes! > 0)
        'durationMinutes': durationMinutes.toString(),
      if (address != null && address!.trim().isNotEmpty)
        'address': address!.trim(),
      if (chairLabel != null && chairLabel!.trim().isNotEmpty)
        'chairLabel': chairLabel!.trim(),
      'totalAmount': totalAmount.toStringAsFixed(2),
      'isPaid': isPaid ? '1' : '0',
      if (paymentMethod != null && paymentMethod!.trim().isNotEmpty)
        'paymentMethod': paymentMethod!.trim(),
    };
  }
}

/// Modal popup shown 15 minutes before the next appointment starts, displaying
/// full booking details tailored for either the consumer or the merchant.
class UpcomingAppointmentPopup extends StatelessWidget {
  const UpcomingAppointmentPopup({
    super.key,
    required this.appointment,
    required this.onDismiss,
    required this.onViewBookings,
    this.now,
  });

  final UpcomingAppointmentDetails appointment;
  final VoidCallback onDismiss;
  final VoidCallback onViewBookings;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final mins = appointment.minutesRemaining(now);
    final countdownLabel = mins <= 1
        ? 'Starting in 1 min'
        : 'Starting in $mins mins';
    final subtitle = appointment.isMerchant
        ? 'Next client arrives soon'
        : 'Your appointment starts soon';
    final amountText = appointment.totalAmount % 1 == 0
        ? '₹${appointment.totalAmount.toInt()}'
        : '₹${appointment.totalAmount.toStringAsFixed(2)}';
    final paymentText = appointment.isPaid
        ? ((appointment.paymentMethod?.trim().isNotEmpty ?? false)
              ? 'Paid · ${appointment.paymentMethod!.trim()}'
              : 'Paid')
        : 'Payment due';

    final detailRows = <_DetailRowData>[
      if (appointment.isMerchant &&
          (appointment.customerName?.trim().isNotEmpty ?? false))
        _DetailRowData(
          icon: Icons.person_outline_rounded,
          label: 'Client',
          value: appointment.customerName!.trim(),
        ),
      if (!appointment.isMerchant &&
          (appointment.studioName?.trim().isNotEmpty ?? false))
        _DetailRowData(
          icon: Icons.storefront_outlined,
          label: 'Salon',
          value: appointment.studioName!.trim(),
        ),
      if (appointment.serviceName.trim().isNotEmpty)
        _DetailRowData(
          icon: Icons.content_cut_rounded,
          label: 'Service',
          value: (appointment.serviceCategory?.trim().isNotEmpty ?? false) &&
                  appointment.serviceCategory!.trim().toLowerCase() !=
                      appointment.serviceName.trim().toLowerCase()
              ? '${appointment.serviceName.trim()} (${appointment.serviceCategory!.trim()})'
              : appointment.serviceName.trim(),
        ),
      if (appointment.barberName.trim().isNotEmpty)
        _DetailRowData(
          icon: Icons.badge_outlined,
          label: 'Stylist',
          value: appointment.barberName.trim(),
        ),
      _DetailRowData(
        icon: Icons.calendar_today_outlined,
        label: 'Date',
        value: appointment.displayDate,
      ),
      _DetailRowData(
        icon: Icons.schedule_rounded,
        label: 'Time',
        value: appointment.durationMinutes != null &&
                appointment.durationMinutes! > 0
            ? '${appointment.displayTime} · ${appointment.durationMinutes} min'
            : appointment.displayTime,
      ),
      if (appointment.chairLabel?.trim().isNotEmpty ?? false)
        _DetailRowData(
          icon: Icons.event_seat_outlined,
          label: 'Chair',
          value: appointment.chairLabel!.trim(),
        ),
      if (!appointment.isMerchant &&
          (appointment.address?.trim().isNotEmpty ?? false))
        _DetailRowData(
          icon: Icons.location_on_outlined,
          label: 'Address',
          value: appointment.address!.trim(),
        ),
      _DetailRowData(
        icon: Icons.payments_outlined,
        label: 'Amount',
        value: '$amountText · $paymentText',
        valueColor: appointment.isPaid
            ? AppColorConstants.success
            : AppColorConstants.warning,
      ),
    ];

    return Dialog(
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420.w,
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColorConstants.accentSoft,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(
                      Icons.alarm_rounded,
                      color: AppColorConstants.primary,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColorConstants.creamBadge,
                            borderRadius: BorderRadius.circular(999.r),
                            border: Border.all(
                              color: AppColorConstants.dividerSand,
                            ),
                          ),
                          child: Text(
                            countdownLabel,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.primary,
                            ),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'Upcoming Appointment',
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onDismiss,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColorConstants.textSecondary,
                      size: 20.sp,
                    ),
                    tooltip: 'Close',
                  ),
                ],
              ),
              if (appointment.displayCode.isNotEmpty) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.sandBackground,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColorConstants.border),
                  ),
                  child: Text(
                    'Booking ID: ${appointment.displayCode}',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.espresso,
                    ),
                  ),
                ),
              ],
              SizedBox(height: 14.h),
              Flexible(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.sandBackground,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColorConstants.dividerWarm),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < detailRows.length; i++) ...[
                          _DetailRow(data: detailRows[i]),
                          if (i != detailRows.length - 1)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              child: Divider(
                                height: 1.h,
                                color: AppColorConstants.dividerWarm,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onDismiss,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.textPrimary,
                        side: const BorderSide(color: AppColorConstants.border),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Got it',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onViewBookings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'View Bookings',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRowData {
  const _DetailRowData({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.data});

  final _DetailRowData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.h),
          child: Icon(
            data.icon,
            size: 16.sp,
            color: AppColorConstants.primary,
          ),
        ),
        SizedBox(width: 8.w),
        SizedBox(
          width: 64.w,
          child: Text(
            data.label,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w500,
              color: AppColorConstants.textSecondary,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            data.value,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w600,
              color: data.valueColor ?? AppColorConstants.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
