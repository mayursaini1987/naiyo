import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking.dart';

class OwnerBookingModel extends OwnerBooking {
  const OwnerBookingModel({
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
}
