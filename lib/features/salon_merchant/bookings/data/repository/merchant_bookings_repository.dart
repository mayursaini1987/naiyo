import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';

/// Contract for loading salon bookings, QR check-in/out, and history editing.
abstract interface class MerchantBookingsRepository {
  Future<Result<List<MerchantBooking>>> getBookings();

  Future<Result<MerchantBooking>> startSessionByQr(String bookingId);

  Future<Result<MerchantBooking>> endSessionByQr(String bookingId);

  Future<Result<MerchantBooking>> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  });

  Future<Result<MerchantBooking>> createWalkInBooking({
    required String customerName,
    required String serviceName,
    required String barberName,
    required double price,
    required int totalMinutes,
  });

  Future<Result<MerchantBooking>> cancelBooking({
    required String bookingId,
    required String reason,
  });
}
