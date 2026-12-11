import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';

/// Contract for loading salon bookings, QR check-in/out, and history editing.
abstract interface class OwnerBookingsRepository {
  Future<Result<List<OwnerBooking>>> getBookings();

  Future<Result<OwnerBooking>> startSessionByQr(String bookingId);

  Future<Result<OwnerBooking>> endSessionByQr(String bookingId);

  Future<Result<OwnerBooking>> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  });

  Future<Result<OwnerBooking>> createWalkInBooking({
    required String customerName,
    required String serviceName,
    required String barberName,
    required double price,
    required int totalMinutes,
  });

  Future<Result<OwnerBooking>> cancelBooking({
    required String bookingId,
    required String reason,
  });
}
