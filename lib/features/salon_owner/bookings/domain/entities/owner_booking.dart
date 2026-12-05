import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking_status.dart';

/// Domain entity representing a customer appointment managed by the salon owner.
class OwnerBooking {
  const OwnerBooking({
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
  final OwnerBookingStatus status;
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

  OwnerBooking copyWith({
    String? serviceName,
    String? barberName,
    double? price,
    OwnerBookingStatus? status,
    String? chairLabel,
    int? remainingSeconds,
  }) {
    return OwnerBooking(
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
