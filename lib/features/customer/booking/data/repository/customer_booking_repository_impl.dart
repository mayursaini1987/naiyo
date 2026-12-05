import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/customer/booking/data/repository/customer_booking_repository.dart';

final class CustomerBookingRepositoryImpl implements CustomerBookingRepository {
  @override
  Future<Result<BookingOptions>> getBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  }) async {
    try {
      return Success(
        BookingOptionsModel(
          studioId: studioId,
          studioName: studioName ?? 'Maison Noir Grooming',
          isVerified: isVerified ?? true,
          services: const [
            SalonServiceItemModel(
              id: 'srv_atelier_cut_beard',
              name: 'Atelier Cut & Beard',
              durationMinutes: 45,
              shortTagline: 'Full grooming ritual',
              fullDescription:
                  'Precision shear & clipper cut, hot towel straight-razor line-up, and cedarwood botanical balm finish. Single-use blades included.',
              price: 48,
            ),
            SalonServiceItemModel(
              id: 'srv_signature_skin_fade',
              name: 'Signature Skin Fade',
              durationMinutes: 35,
              shortTagline: 'Taper & wash',
              fullDescription:
                  'Seamless zero-gap skin fade tailored to your head shape with clarifying scalp wash and matte clay styling. Single-use guards included.',
              price: 38,
            ),
          ],
          dates: const [
            BookingDateOptionModel(
              id: 'date_dec_5',
              topLabel: 'Today',
              dateLabel: 'Dec 5',
            ),
            BookingDateOptionModel(
              id: 'date_dec_6',
              topLabel: 'Sat',
              dateLabel: 'Dec 6',
            ),
            BookingDateOptionModel(
              id: 'date_dec_7',
              topLabel: 'Sun',
              dateLabel: 'Dec 7',
            ),
          ],
          timeSlots: const ['4:30 PM', '5:15 PM', '6:00 PM'],
          barbers: const [
            BarberProfileModel(
              id: 'barber_julien',
              name: 'Julien M.',
              rating: 4.9,
              availableSlot: '4:30 PM',
            ),
            BarberProfileModel(
              id: 'barber_elena',
              name: 'Elena V.',
              rating: 4.8,
              availableSlot: '5:15 PM',
            ),
          ],
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to load booking options: $e'));
    }
  }

  @override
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
  }) async {
    try {
      final suffix = DateTime.now().millisecondsSinceEpoch % 10000;
      final bookingId = 'NY-${suffix.toString().padLeft(4, '0')}';

      return Success(
        BookingTicketModel(
          bookingId: bookingId,
          qrPayload: 'NAIYO|$bookingId|$studioId|$serviceId|$barberId|$timeSlot',
          studioName: studioName,
          serviceName: serviceName,
          dateLabel: dateLabel,
          timeSlot: timeSlot,
          barberName: barberName,
          totalAmount: totalAmount,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Booking confirmation failed: $e'));
    }
  }
}
