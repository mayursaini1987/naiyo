import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';

class MerchantBookingModel extends MerchantBooking {
  const MerchantBookingModel({
    required super.id,
    required super.bookingCode,
    required super.customerName,
    required super.serviceName,
    super.serviceCategory,
    super.barberId,
    required super.barberName,
    required super.timeLabel,
    super.dateLabel,
    super.timeSlot,
    super.scheduledAt,
    required super.price,
    required super.status,
    super.chairLabel,
    super.totalMinutes,
    super.remainingSeconds,
    super.isPrepaid,
    super.cancelReason,
    super.proposedDateLabel,
    super.proposedTimeSlot,
    super.merchantNote,
    super.qrScannedAt,
    super.qrScannedBy,
    super.isQrScanned,
    super.noShowMarkedAt,
    super.attendanceStatus,
  });

  factory MerchantBookingModel.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        parseJsonString(json['status'], 'pending').toLowerCase();
    final status = switch (rawStatus) {
      'pending' ||
      'requested' ||
      'pending_approval' ||
      'awaiting_approval' => MerchantBookingStatus.pending,
      'time_proposed' ||
      'timeproposed' ||
      'proposed' ||
      'counter_proposed' ||
      'new_time_proposed' => MerchantBookingStatus.pending,
      'accepted' ||
      'confirmed' ||
      'approved' ||
      'upcoming' => MerchantBookingStatus.upcoming,
      'live' => MerchantBookingStatus.live,
      'completed' => MerchantBookingStatus.completed,
      'no_show' || 'noshow' || 'no-show' => MerchantBookingStatus.noShow,
      'cancelled' ||
      'canceled' ||
      'rejected' ||
      'declined' => MerchantBookingStatus.cancelled,
      _ => MerchantBookingStatus.upcoming,
    };

    final rawCode = parseJsonString(
      json['bookingCode'] ?? json['booking_code'],
    );
    final formattedCode = rawCode.isEmpty
        ? '#NYO'
        : (rawCode.startsWith('#') ? rawCode : '#$rawCode');

    return MerchantBookingModel(
      id: parseJsonString(json['id']),
      bookingCode: formattedCode,
      customerName: parseJsonString(
        json['customerName'] ?? json['customer_name'],
        'Consumer',
      ),
      serviceName: parseJsonString(
        json['serviceName'] ?? json['service_name'],
      ),
      serviceCategory: parseJsonNullableString(
        json['serviceCategory'] ??
            json['service_category'] ??
            json['serviceType'] ??
            json['service_type'],
      ),
      barberId: parseJsonNullableString(
        json['barberId'] ??
            json['barber_id'] ??
            json['staffId'] ??
            json['staff_id'],
      ),
      barberName: parseJsonString(
        json['barberName'] ?? json['barber_name'],
        'Any',
      ),
      timeLabel: parseJsonString(
        json['timeLabel'] ?? json['dateTimeLabel'] ?? json['timeSlot'],
      ),
      dateLabel: parseJsonNullableString(
        json['dateLabel'] ?? json['date_label'],
      ),
      timeSlot: parseJsonNullableString(
        json['timeSlot'] ?? json['time_slot'],
      ),
      scheduledAt: DateTime.tryParse(
        parseJsonString(json['scheduledAt'] ?? json['scheduled_at']),
      )?.toLocal(),
      price: parseJsonDouble(json['price'] ?? json['totalAmount']),
      status: status,
      chairLabel: (json['chairLabel'] ?? json['chair_label']) as String?,
      totalMinutes: parseJsonInt(
        json['totalMinutes'] ?? json['total_minutes'],
        45,
      ),
      remainingSeconds: parseJsonInt(
        json['remainingSeconds'] ?? json['remaining_seconds'],
      ),
      isPrepaid: parseJsonBool(json['isPrepaid'] ?? json['is_prepaid'], true),
      cancelReason: parseJsonNullableString(
        json['cancelReason'] ??
            json['cancel_reason'] ??
            json['declineReason'] ??
            json['decline_reason'] ??
            json['rejectionReason'] ??
            json['rejection_reason'],
      ),
      proposedDateLabel: parseJsonNullableString(
        json['proposedDateLabel'] ??
            json['proposed_date_label'] ??
            json['newDateLabel'] ??
            json['new_date_label'],
      ),
      proposedTimeSlot: parseJsonNullableString(
        json['proposedTimeSlot'] ??
            json['proposed_time_slot'] ??
            json['newTimeSlot'] ??
            json['new_time_slot'],
      ),
      merchantNote: parseJsonNullableString(
        json['merchantNote'] ?? json['merchant_note'] ?? json['note'],
      ),
      qrScannedAt: DateTime.tryParse(
        parseJsonString(json['qrScannedAt'] ?? json['qr_scanned_at']),
      )?.toLocal(),
      qrScannedBy: parseJsonNullableString(
        json['qrScannedBy'] ?? json['qr_scanned_by'],
      ),
      isQrScanned: parseJsonBool(
        json['isQrScanned'] ?? json['is_qr_scanned'],
        status == MerchantBookingStatus.live ||
            status == MerchantBookingStatus.completed ||
            parseJsonString(json['qrScannedAt'] ?? json['qr_scanned_at'])
                .isNotEmpty,
      ),
      noShowMarkedAt: DateTime.tryParse(
        parseJsonString(json['noShowMarkedAt'] ?? json['no_show_marked_at']),
      )?.toLocal(),
      attendanceStatus: parseJsonNullableString(
        json['attendanceStatus'] ?? json['attendance_status'],
      ),
    );
  }
}
