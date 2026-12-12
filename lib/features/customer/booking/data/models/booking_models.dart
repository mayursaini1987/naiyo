import 'package:naiyo/features/customer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/customer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/customer/booking/data/models/salon_service_item.dart';

class SalonServiceItemModel extends SalonServiceItem {
  const SalonServiceItemModel({
    required super.id,
    required super.name,
    required super.durationMinutes,
    required super.shortTagline,
    required super.fullDescription,
    required super.price,
    super.imageAsset,
  });
}

class BarberProfileModel extends BarberProfile {
  const BarberProfileModel({
    required super.id,
    required super.name,
    required super.rating,
    required super.availableSlot,
    super.reviewCount,
    super.specialty,
    super.avatarUrl,
  });
}

class BookingDateOptionModel extends BookingDateOption {
  const BookingDateOptionModel({
    required super.id,
    required super.topLabel,
    required super.dateLabel,
    super.fullDateLabel,
  });
}

class BookingOptionsModel extends BookingOptions {
  const BookingOptionsModel({
    required super.studioId,
    required super.studioName,
    required super.isVerified,
    required super.services,
    required super.dates,
    required super.timeSlots,
    required super.barbers,
  });
}

class BookingTicketModel extends BookingTicket {
  const BookingTicketModel({
    required super.bookingId,
    required super.qrPayload,
    required super.studioName,
    required super.serviceName,
    required super.dateLabel,
    required super.timeSlot,
    required super.barberName,
    required super.totalAmount,
  });
}
