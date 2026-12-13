import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';

class MerchantBookingModel extends MerchantBooking {
  const MerchantBookingModel({
    required super.id,
    required super.bookingCode,
    required super.customerName,
    required super.serviceName,
    required super.barberName,
    required super.timeLabel,
    required super.price,
    required super.status,
    super.chairLabel,
    super.totalMinutes,
    super.remainingSeconds,
    super.isPrepaid,
    super.cancelReason,
  });

  factory MerchantBookingModel.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        parseJsonString(json['status'], 'upcoming').toLowerCase();
    final status = switch (rawStatus) {
      'live' => MerchantBookingStatus.live,
      'completed' => MerchantBookingStatus.completed,
      'cancelled' => MerchantBookingStatus.cancelled,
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
      barberName: parseJsonString(
        json['barberName'] ?? json['barber_name'],
        'Any barber',
      ),
      timeLabel: parseJsonString(
        json['timeLabel'] ?? json['dateTimeLabel'] ?? json['timeSlot'],
      ),
      price: parseJsonDouble(json['price'] ?? json['totalAmount']),
      status: status,
      chairLabel: (json['chairLabel'] ?? json['chair_label']) as String?,
      totalMinutes: parseJsonInt(json['totalMinutes'], 45),
      remainingSeconds: parseJsonInt(
        json['remainingSeconds'] ?? json['remaining_seconds'],
      ),
      isPrepaid: parseJsonBool(json['isPrepaid'] ?? json['is_prepaid'], true),
      cancelReason:
          (json['cancelReason'] ?? json['cancel_reason']) as String?,
    );
  }
}
