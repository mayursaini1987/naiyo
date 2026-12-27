import 'package:naiyo/core/network/json_parsers.dart';

/// Lifecycle of a consumer's booking request before/after salon approval.
enum BookingRequestStatus {
  pending,
  accepted,
  rejected,
  timeProposed,
  cancelled,
}

/// Returns true when a booking has no specific stylist selected ("Any").
bool isAnyStylistSelection(String? barberName, {String? barberId}) {
  if (barberId != null && barberId.trim().isNotEmpty) return false;
  final normalized = (barberName ?? '').trim().toLowerCase();
  return normalized.isEmpty ||
      normalized == 'any' ||
      normalized == 'any barber' ||
      normalized == 'any stylist' ||
      normalized == 'any available' ||
      normalized == 'any available stylist';
}

/// Formats a stylist name for display, normalizing unassigned values to "Any".
String formatStylistDisplayName(String? barberName, {String? barberId}) {
  if (isAnyStylistSelection(barberName, barberId: barberId)) return 'Any';
  return barberName!.trim();
}

/// Booking request shared between the consumer booking flow and the salon
/// owner's booking approval queue.
class BookingRequest {
  const BookingRequest({
    required this.id,
    required this.bookingCode,
    required this.studioId,
    required this.studioName,
    required this.customerName,
    required this.serviceId,
    required this.serviceName,
    required this.barberId,
    required this.barberName,
    required this.dateLabel,
    required this.timeSlot,
    required this.totalAmount,
    this.totalMinutes = 45,
    this.isPrepaid = false,
    this.paymentMethod,
    this.status = BookingRequestStatus.pending,
    this.address = '',
    this.imageAsset = '',
    this.proposedDateLabel,
    this.proposedTimeSlot,
    this.merchantNote,
    this.declineReason,
    this.createdAt,
  });

  final String id;
  final String bookingCode;
  final String studioId;
  final String studioName;
  final String customerName;
  final String serviceId;
  final String serviceName;
  final String barberId;
  final String barberName;
  final String dateLabel;
  final String timeSlot;
  final double totalAmount;
  final int totalMinutes;
  final bool isPrepaid;
  final String? paymentMethod;
  final BookingRequestStatus status;
  final String address;
  final String imageAsset;

  /// Counter-offer from the salon owner. Set when [status] is
  /// [BookingRequestStatus.timeProposed].
  final String? proposedDateLabel;
  final String? proposedTimeSlot;
  final String? merchantNote;
  final String? declineReason;
  final DateTime? createdAt;

  bool get hasProposedTime =>
      (proposedDateLabel?.trim().isNotEmpty ?? false) &&
      (proposedTimeSlot?.trim().isNotEmpty ?? false);

  String get dateTimeLabel => '$dateLabel · $timeSlot';

  String get proposedTimeLabel => hasProposedTime
      ? '$proposedDateLabel · $proposedTimeSlot'
      : '';

  factory BookingRequest.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        parseJsonString(json['status'], 'pending').toLowerCase();
    final status = switch (rawStatus) {
      'accepted' || 'confirmed' || 'approved' => BookingRequestStatus.accepted,
      'rejected' || 'declined' => BookingRequestStatus.rejected,
      'time_proposed' ||
      'timeproposed' ||
      'proposed' ||
      'counter_proposed' ||
      'new_time_proposed' => BookingRequestStatus.timeProposed,
      'cancelled' || 'canceled' => BookingRequestStatus.cancelled,
      _ => BookingRequestStatus.pending,
    };
    final rawDateLabel = parseJsonString(
      json['dateLabel'] ?? json['date_label'],
    );
    final rawTimeSlot = parseJsonString(
      json['timeSlot'] ?? json['time_slot'],
    );
    return BookingRequest(
      id: parseJsonString(json['id']),
      bookingCode: parseJsonString(
        json['bookingCode'] ?? json['booking_code'] ?? json['id'],
      ),
      studioId: parseJsonString(json['studioId'] ?? json['studio_id']),
      studioName: parseJsonString(
        json['studioName'] ?? json['studio_name'],
        'Naiyo Studio',
      ),
      customerName: parseJsonString(
        json['customerName'] ?? json['customer_name'],
        'Consumer',
      ),
      serviceId: parseJsonString(json['serviceId'] ?? json['service_id']),
      serviceName: parseJsonString(
        json['serviceName'] ?? json['service_name'],
      ),
      barberId: parseJsonString(json['barberId'] ?? json['barber_id']),
      barberName: parseJsonString(
        json['barberName'] ?? json['barber_name'],
        'Any',
      ),
      dateLabel: rawDateLabel,
      timeSlot: rawTimeSlot,
      totalAmount: parseJsonDouble(json['totalAmount'] ?? json['price']),
      totalMinutes: parseJsonInt(
        json['totalMinutes'] ?? json['total_minutes'] ?? json['durationMinutes'],
        45,
      ),
      isPrepaid: parseJsonBool(json['isPrepaid'] ?? json['is_prepaid'], false),
      paymentMethod: parseJsonNullableString(
        json['paymentMethod'] ?? json['payment_method'],
      ),
      status: status,
      address: parseJsonString(json['address']),
      imageAsset: parseJsonString(
        json['imageAsset'] ?? json['image_asset'] ?? json['imageUrl'],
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
      declineReason: parseJsonNullableString(
        json['declineReason'] ??
            json['decline_reason'] ??
            json['rejectionReason'] ??
            json['rejection_reason'] ??
            json['cancelReason'] ??
            json['cancel_reason'],
      ),
      createdAt: DateTime.tryParse(
        parseJsonString(json['createdAt'] ?? json['created_at']),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingCode': bookingCode,
      'studioId': studioId,
      'studioName': studioName,
      'customerName': customerName,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'barberId': barberId,
      'barberName': barberName,
      'dateLabel': dateLabel,
      'timeSlot': timeSlot,
      'totalAmount': totalAmount,
      'totalMinutes': totalMinutes,
      'isPrepaid': isPrepaid,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      'status': status.name,
      'address': address,
      'imageAsset': imageAsset,
      if (proposedDateLabel != null) 'proposedDateLabel': proposedDateLabel,
      if (proposedTimeSlot != null) 'proposedTimeSlot': proposedTimeSlot,
      if (merchantNote != null) 'merchantNote': merchantNote,
      if (declineReason != null) 'declineReason': declineReason,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  BookingRequest copyWith({
    String? id,
    String? bookingCode,
    String? studioId,
    String? studioName,
    String? customerName,
    String? serviceId,
    String? serviceName,
    String? barberId,
    String? barberName,
    String? dateLabel,
    String? timeSlot,
    double? totalAmount,
    int? totalMinutes,
    bool? isPrepaid,
    String? paymentMethod,
    BookingRequestStatus? status,
    String? address,
    String? imageAsset,
    String? proposedDateLabel,
    String? proposedTimeSlot,
    String? merchantNote,
    String? declineReason,
    DateTime? createdAt,
    bool clearProposal = false,
    bool clearDeclineReason = false,
  }) {
    return BookingRequest(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      studioId: studioId ?? this.studioId,
      studioName: studioName ?? this.studioName,
      customerName: customerName ?? this.customerName,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      barberId: barberId ?? this.barberId,
      barberName: barberName ?? this.barberName,
      dateLabel: dateLabel ?? this.dateLabel,
      timeSlot: timeSlot ?? this.timeSlot,
      totalAmount: totalAmount ?? this.totalAmount,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      isPrepaid: isPrepaid ?? this.isPrepaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      address: address ?? this.address,
      imageAsset: imageAsset ?? this.imageAsset,
      proposedDateLabel: clearProposal
          ? null
          : (proposedDateLabel ?? this.proposedDateLabel),
      proposedTimeSlot: clearProposal
          ? null
          : (proposedTimeSlot ?? this.proposedTimeSlot),
      merchantNote: clearProposal
          ? null
          : (merchantNote ?? this.merchantNote),
      declineReason: clearDeclineReason
          ? null
          : (declineReason ?? this.declineReason),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
