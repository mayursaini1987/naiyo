import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';

/// Domain entity representing a consumer appointment managed by the salon merchant.
class MerchantBooking {
  const MerchantBooking({
    required this.id,
    required this.bookingCode,
    required this.customerName,
    required this.serviceName,
    required this.barberName,
    required this.timeLabel,
    required this.price,
    required this.status,
    this.chairLabel,
    this.totalMinutes = 45,
    this.remainingSeconds = 0,
    this.isPrepaid = true,
    this.cancelReason,
  });

  final String id;
  final String bookingCode;
  final String customerName;
  final String serviceName;
  final String barberName;
  final String timeLabel;
  final double price;
  final MerchantBookingStatus status;
  final String? chairLabel;
  final int totalMinutes;
  final int remainingSeconds;
  final bool isPrepaid;
  final String? cancelReason;

  String get formattedRemaining {
    final mins = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  MerchantBooking copyWith({
    String? serviceName,
    String? barberName,
    double? price,
    MerchantBookingStatus? status,
    String? chairLabel,
    int? remainingSeconds,
  }) {
    return MerchantBooking(
      id: id,
      bookingCode: bookingCode,
      customerName: customerName,
      serviceName: serviceName ?? this.serviceName,
      barberName: barberName ?? this.barberName,
      timeLabel: timeLabel,
      price: price ?? this.price,
      status: status ?? this.status,
      chairLabel: chairLabel ?? this.chairLabel,
      totalMinutes: totalMinutes,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isPrepaid: isPrepaid,
      cancelReason: cancelReason,
    );
  }
}
