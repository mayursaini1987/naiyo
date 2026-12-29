import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';

/// Lifecycle tabs shown on the consumer Bookings screen.
enum CustomerBookingStatus {
  pending,
  timeProposed,
  upcoming,
  completed,
  cancelled,
  noShow,
}

/// Consumer booking entry displayed in the Upcoming, Completed, or Cancelled tabs.
class CustomerBookingItem {
  const CustomerBookingItem({
    required this.id,
    required this.serviceId,
    required this.dateTimeLabel,
    required this.studioId,
    required this.studioName,
    required this.address,
    required this.imageAsset,
    required this.serviceName,
    this.serviceCategory,
    required this.barberName,
    required this.dateLabel,
    required this.timeSlot,
    required this.totalAmount,
    required this.remindMe,
    required this.status,
    this.proposedDateLabel,
    this.proposedTimeSlot,
    this.merchantNote,
    this.cancelReason,
    this.isPaid = true,
    this.paymentMethod,
    this.scheduledAt,
    this.totalMinutes,
    this.qrScannedAt,
    this.qrScannedBy,
    this.isQrScanned = false,
    this.noShowMarkedAt,
    this.attendanceStatus,
  });

  final String id;
  final String serviceId;
  final String dateTimeLabel;
  final String studioId;
  final String studioName;
  final String address;
  final String imageAsset;
  final String serviceName;
  final String? serviceCategory;
  final String barberName;
  final String dateLabel;
  final String timeSlot;
  final double totalAmount;
  final bool remindMe;
  final CustomerBookingStatus status;
  final String? proposedDateLabel;
  final String? proposedTimeSlot;
  final String? merchantNote;
  final String? cancelReason;
  final bool isPaid;
  final String? paymentMethod;
  final DateTime? scheduledAt;
  final int? totalMinutes;
  final DateTime? qrScannedAt;
  final String? qrScannedBy;
  final bool isQrScanned;
  final DateTime? noShowMarkedAt;
  final String? attendanceStatus;

  /// True when the merchant has confirmed the booking and payment is still due.
  bool get needsPayment =>
      status == CustomerBookingStatus.upcoming && !isPaid;

  bool get hasProposedTime =>
      (proposedDateLabel?.trim().isNotEmpty ?? false) &&
      (proposedTimeSlot?.trim().isNotEmpty ?? false);

  String get proposedTimeLabel =>
      hasProposedTime ? '$proposedDateLabel · $proposedTimeSlot' : '';

  bool get isPendingApproval =>
      status == CustomerBookingStatus.pending ||
      status == CustomerBookingStatus.timeProposed;

  factory CustomerBookingItem.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        parseJsonString(json['status'], 'upcoming').toLowerCase();
    final parsedStatus = switch (rawStatus) {
      'pending' ||
      'requested' ||
      'pending_approval' ||
      'awaiting_approval' => CustomerBookingStatus.pending,
      'time_proposed' ||
      'timeproposed' ||
      'proposed' ||
      'counter_proposed' ||
      'new_time_proposed' => CustomerBookingStatus.timeProposed,
      'completed' => CustomerBookingStatus.completed,
      'no_show' || 'noshow' || 'no-show' => CustomerBookingStatus.noShow,
      'cancelled' ||
      'canceled' ||
      'rejected' ||
      'declined' => CustomerBookingStatus.cancelled,
      _ => CustomerBookingStatus.upcoming,
    };

    final rawImage =
        parseJsonString(json['imageAsset'] ?? json['image_asset']);
    final code = parseJsonString(
      json['bookingCode'] ?? json['booking_code'] ?? json['serviceId'],
    );
    final displayServiceId = code.startsWith('#') ? code : '#$code';
    final dateLabel = parseJsonString(json['dateLabel'] ?? json['date_label']);
    final timeSlot = parseJsonString(json['timeSlot'] ?? json['time_slot']);
    final dateTimeLabel = parseJsonString(
      json['dateTimeLabel'] ?? json['date_time_label'],
      [dateLabel, timeSlot].where((s) => s.isNotEmpty).join(' - '),
    );

    final rawPaymentStatus = parseJsonNullableString(
      json['paymentStatus'] ?? json['payment_status'],
    )?.toLowerCase();
    final hasExplicitPaidFlag = json.containsKey('isPaid') ||
        json.containsKey('is_paid') ||
        json.containsKey('isPrepaid') ||
        json.containsKey('is_prepaid');
    final isPaid = switch (rawPaymentStatus) {
      'paid' || 'completed' || 'succeeded' || 'success' => true,
      'unpaid' ||
      'pending' ||
      'awaiting_payment' ||
      'payment_pending' ||
      'payment_due' ||
      'due' ||
      'required' => false,
      _ => hasExplicitPaidFlag
          ? parseJsonBool(
              json['isPaid'] ??
                  json['is_paid'] ??
                  json['isPrepaid'] ??
                  json['is_prepaid'],
              false,
            )
          : parsedStatus == CustomerBookingStatus.completed,
    };

    return CustomerBookingItem(
      id: parseJsonString(json['id']),
      serviceId: displayServiceId == '#' ? '' : displayServiceId,
      dateTimeLabel: dateTimeLabel,
      studioId: parseJsonString(json['studioId'] ?? json['studio_id']),
      studioName: parseJsonString(
        json['studioName'] ?? json['studio_name'],
        'Naiyo Studio',
      ),
      address: parseJsonString(json['address']),
      imageAsset: rawImage,
      serviceName:
          parseJsonString(json['serviceName'] ?? json['service_name']),
      serviceCategory: parseJsonNullableString(
        json['serviceCategory'] ??
            json['service_category'] ??
            json['serviceType'] ??
            json['service_type'],
      ),
      barberName: parseJsonString(
        json['barberName'] ?? json['barber_name'],
        'Any',
      ),
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      totalAmount: parseJsonDouble(json['totalAmount'] ?? json['price']),
      remindMe: parseJsonBool(json['remindMe'] ?? json['remind_me']),
      status: parsedStatus,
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
      cancelReason: parseJsonNullableString(
        json['cancelReason'] ??
            json['cancel_reason'] ??
            json['declineReason'] ??
            json['decline_reason'] ??
            json['rejectionReason'] ??
            json['rejection_reason'],
      ),
      isPaid: isPaid,
      paymentMethod: parseJsonNullableString(
        json['paymentMethod'] ?? json['payment_method'],
      ),
      scheduledAt: DateTime.tryParse(
        parseJsonString(json['scheduledAt'] ?? json['scheduled_at']),
      )?.toLocal(),
      totalMinutes: _parseOptionalPositiveInt(
        json['totalMinutes'] ??
            json['total_minutes'] ??
            json['durationMinutes'] ??
            json['duration_minutes'],
      ),
      qrScannedAt: DateTime.tryParse(
        parseJsonString(json['qrScannedAt'] ?? json['qr_scanned_at']),
      )?.toLocal(),
      qrScannedBy: parseJsonNullableString(
        json['qrScannedBy'] ?? json['qr_scanned_by'],
      ),
      isQrScanned: parseJsonBool(
        json['isQrScanned'] ?? json['is_qr_scanned'],
        parsedStatus == CustomerBookingStatus.completed ||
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

  static int? _parseOptionalPositiveInt(dynamic raw) {
    final parsed = parseJsonInt(raw);
    return parsed > 0 ? parsed : null;
  }

  CustomerBookingItem copyWith({
    String? barberName,
    String? dateLabel,
    String? timeSlot,
    String? dateTimeLabel,
    bool? remindMe,
    CustomerBookingStatus? status,
    String? proposedDateLabel,
    String? proposedTimeSlot,
    String? merchantNote,
    String? cancelReason,
    bool? isPaid,
    String? paymentMethod,
    DateTime? scheduledAt,
    int? totalMinutes,
    DateTime? qrScannedAt,
    String? qrScannedBy,
    bool? isQrScanned,
    DateTime? noShowMarkedAt,
    String? attendanceStatus,
    bool clearProposal = false,
  }) {
    return CustomerBookingItem(
      id: id,
      serviceId: serviceId,
      dateTimeLabel: dateTimeLabel ?? this.dateTimeLabel,
      studioId: studioId,
      studioName: studioName,
      address: address,
      imageAsset: imageAsset,
      serviceName: serviceName,
      serviceCategory: serviceCategory,
      barberName: barberName ?? this.barberName,
      dateLabel: dateLabel ?? this.dateLabel,
      timeSlot: timeSlot ?? this.timeSlot,
      totalAmount: totalAmount,
      remindMe: remindMe ?? this.remindMe,
      status: status ?? this.status,
      proposedDateLabel: clearProposal
          ? null
          : (proposedDateLabel ?? this.proposedDateLabel),
      proposedTimeSlot: clearProposal
          ? null
          : (proposedTimeSlot ?? this.proposedTimeSlot),
      merchantNote: clearProposal ? null : (merchantNote ?? this.merchantNote),
      cancelReason: cancelReason ?? this.cancelReason,
      isPaid: isPaid ?? this.isPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      qrScannedAt: qrScannedAt ?? this.qrScannedAt,
      qrScannedBy: qrScannedBy ?? this.qrScannedBy,
      isQrScanned: isQrScanned ?? this.isQrScanned,
      noShowMarkedAt: noShowMarkedAt ?? this.noShowMarkedAt,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
    );
  }

  /// Converts this booking into a [BookingTicket] for viewing the QR E-Receipt.
  BookingTicket toTicket() {
    final cleanCode = serviceId.replaceFirst('#', '');
    return BookingTicket(
      bookingId: cleanCode,
      qrPayload: 'NAIYO|$cleanCode|$studioId|$serviceName|$barberName|$timeSlot',
      studioName: studioName,
      serviceName: serviceName,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      barberName: barberName,
      totalAmount: totalAmount,
      address: address,
    );
  }
}
