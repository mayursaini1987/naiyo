import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';

/// Contract for fetching studio booking options, managing consumer bookings, and
/// sending booking requests to the salon owner for approval.
abstract interface class CustomerBookingRepository {
  Future<Result<BookingOptions>> getBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  });

  /// Fetches live date & time-slot availability for a studio (optionally filtered
  /// by date in YYYY-MM-DD format and/or staffId).
  Future<Result<Map<String, dynamic>>> getStudioAvailability({
    required String studioId,
    String? date,
    String? staffId,
  });

  /// Sends a booking request to the salon owner instead of booking the slot
  /// directly. The returned item starts in [CustomerBookingStatus.pending].
  Future<Result<CustomerBookingItem>> requestBooking({
    required String studioId,
    required String studioName,
    required String customerName,
    required String serviceId,
    required String serviceName,
    required String dateLabel,
    required String timeSlot,
    required String barberId,
    required String barberName,
    required double totalAmount,
    int totalMinutes = 45,
    String? paymentMethod,
    String? promoCode,
  });

  /// Accepts or declines a new timing proposed by the salon owner.
  Future<Result<CustomerBookingItem>> respondToTimeProposal({
    required String bookingId,
    required bool accept,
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

  /// Completes payment for a booking after the merchant has confirmed it.
  Future<Result<CustomerBookingItem>> payForBooking({
    required String bookingId,
    required String paymentMethod,
    String? promoCode,
  });
}
