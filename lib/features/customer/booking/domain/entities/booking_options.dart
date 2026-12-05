import 'package:naiyo/features/customer/booking/domain/entities/barber_profile.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_date_option.dart';
import 'package:naiyo/features/customer/booking/domain/entities/salon_service_item.dart';

/// Complete booking configuration loaded for a selected salon studio.
class BookingOptions {
  const BookingOptions({
    required this.studioId,
    required this.studioName,
    required this.isVerified,
    required this.services,
    required this.dates,
    required this.timeSlots,
    required this.barbers,
  });

  final String studioId;
  final String studioName;
  final bool isVerified;
  final List<SalonServiceItem> services;
  final List<BookingDateOption> dates;
  final List<String> timeSlots;
  final List<BarberProfile> barbers;
}
