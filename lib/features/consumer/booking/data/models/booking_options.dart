import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';

/// Availability metadata for a single time slot on a given date.
class BookingTimeSlotOption {
  const BookingTimeSlotOption({
    required this.time,
    this.isAvailable = true,
    this.isBlocked = false,
    this.isBooked = false,
    this.isPast = false,
    this.remainingCapacity = 1,
    this.status = 'available',
    this.blockReason,
  });

  final String time;
  final bool isAvailable;
  final bool isBlocked;
  final bool isBooked;
  final bool isPast;
  final int remainingCapacity;
  final String status;
  final String? blockReason;
}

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
    this.slotOptions = const [],
    this.selectedDateIso,
    this.nextAvailableSlotLabel,
  });

  final String studioId;
  final String studioName;
  final bool isVerified;
  final List<SalonServiceItem> services;
  final List<BookingDateOption> dates;
  final List<String> timeSlots;
  final List<BarberProfile> barbers;
  final List<BookingTimeSlotOption> slotOptions;
  final String? selectedDateIso;
  final String? nextAvailableSlotLabel;
}
