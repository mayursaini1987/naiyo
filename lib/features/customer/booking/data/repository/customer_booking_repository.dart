import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/customer/booking/data/models/customer_booking_item.dart';

/// Contract for fetching studio booking options, managing customer bookings, and confirming reservations.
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

  Future<Result<List<CustomerBookingItem>>> getCustomerBookings();

  Future<Result<CustomerBookingItem>> toggleRemindMe({
    required String bookingId,
    required bool remindMe,
  });

  Future<Result<CustomerBookingItem>> rescheduleBooking({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
  });

  Future<Result<CustomerBookingItem>> cancelBooking(String bookingId);
}
