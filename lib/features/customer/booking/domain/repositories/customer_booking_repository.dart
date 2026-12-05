import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_options.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_ticket.dart';

/// Contract for fetching studio booking options and confirming paid reservations.
abstract interface class CustomerBookingRepository {
  Future<Result<BookingOptions>> getBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  });

  Future<Result<BookingTicket>> confirmBooking({
    required String studioId,
    required String studioName,
    required String serviceId,
    required String serviceName,
    required String dateLabel,
    required String timeSlot,
    required String barberId,
    required String barberName,
    required double totalAmount,
  });
}
