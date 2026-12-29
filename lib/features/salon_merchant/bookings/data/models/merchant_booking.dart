import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';

/// Domain entity representing a consumer appointment managed by the salon merchant.
class MerchantBooking {
  const MerchantBooking({
    required this.id,
    required this.bookingCode,
    required this.customerName,
    required this.serviceName,
    this.serviceCategory,
    this.barberId,
    required this.barberName,
    required this.timeLabel,
    this.dateLabel,
    this.timeSlot,
    this.scheduledAt,
    required this.price,
    required this.status,
    this.chairLabel,
    this.totalMinutes = 45,
    this.remainingSeconds = 0,
    this.isPrepaid = true,
    this.cancelReason,
    this.proposedDateLabel,
    this.proposedTimeSlot,
    this.merchantNote,
    this.qrScannedAt,
    this.qrScannedBy,
    this.isQrScanned = false,
    this.noShowMarkedAt,
    this.attendanceStatus,
  });

  final String id;
  final String bookingCode;
  final String customerName;
  final String serviceName;
  final String? serviceCategory;
  final String? barberId;
  final String barberName;
  final String timeLabel;
  final String? dateLabel;
  final String? timeSlot;
  final DateTime? scheduledAt;
  final double price;
  final MerchantBookingStatus status;
  final String? chairLabel;
  final int totalMinutes;
  final int remainingSeconds;
  final bool isPrepaid;
  final String? cancelReason;

  /// Counter-offer time proposed to the consumer while the request is pending.
  final String? proposedDateLabel;
  final String? proposedTimeSlot;
  final String? merchantNote;

  /// Chair pass QR check-in / attendance tracking.
  final DateTime? qrScannedAt;
  final String? qrScannedBy;
  final bool isQrScanned;
  final DateTime? noShowMarkedAt;
  final String? attendanceStatus;

  /// True when a merchant can mark this booking as a No-Show (no QR scan recorded yet).
  bool get canMarkNoShow =>
      status == MerchantBookingStatus.upcoming &&
      !isQrScanned &&
      qrScannedAt == null;

  bool get hasProposedTime =>
      (proposedDateLabel?.trim().isNotEmpty ?? false) &&
      (proposedTimeSlot?.trim().isNotEmpty ?? false);

  String get proposedTimeLabel =>
      hasProposedTime ? '$proposedDateLabel · $proposedTimeSlot' : '';

  String get formattedRemaining {
    final mins = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  MerchantBooking copyWith({
    String? serviceName,
    String? barberId,
    String? barberName,
    String? dateLabel,
    String? timeSlot,
    DateTime? scheduledAt,
    double? price,
    MerchantBookingStatus? status,
    String? chairLabel,
    int? remainingSeconds,
    String? cancelReason,
    String? proposedDateLabel,
    String? proposedTimeSlot,
    String? merchantNote,
    DateTime? qrScannedAt,
    String? qrScannedBy,
    bool? isQrScanned,
    DateTime? noShowMarkedAt,
    String? attendanceStatus,
    bool clearProposal = false,
  }) {
    return MerchantBooking(
      id: id,
      bookingCode: bookingCode,
      customerName: customerName,
      serviceName: serviceName ?? this.serviceName,
      serviceCategory: serviceCategory,
      barberId: barberId ?? this.barberId,
      barberName: barberName ?? this.barberName,
      timeLabel: timeLabel,
      dateLabel: dateLabel ?? this.dateLabel,
      timeSlot: timeSlot ?? this.timeSlot,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      price: price ?? this.price,
      status: status ?? this.status,
      chairLabel: chairLabel ?? this.chairLabel,
      totalMinutes: totalMinutes,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isPrepaid: isPrepaid,
      cancelReason: cancelReason ?? this.cancelReason,
      proposedDateLabel: clearProposal
          ? null
          : (proposedDateLabel ?? this.proposedDateLabel),
      proposedTimeSlot: clearProposal
          ? null
          : (proposedTimeSlot ?? this.proposedTimeSlot),
      merchantNote: clearProposal ? null : (merchantNote ?? this.merchantNote),
      qrScannedAt: qrScannedAt ?? this.qrScannedAt,
      qrScannedBy: qrScannedBy ?? this.qrScannedBy,
      isQrScanned: isQrScanned ?? this.isQrScanned,
      noShowMarkedAt: noShowMarkedAt ?? this.noShowMarkedAt,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
    );
  }
}
