import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_date_option.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';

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

  factory SalonServiceItemModel.fromJson(Map<String, dynamic> json) {
    final desc = parseJsonString(json['description']);
    final category = parseJsonString(json['category']);
    return SalonServiceItemModel(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      durationMinutes: parseJsonInt(
        json['durationMinutes'] ?? json['duration_minutes'],
        30,
      ),
      shortTagline: category.isNotEmpty ? category : 'Studio Service',
      fullDescription: desc.isNotEmpty
          ? desc
          : 'Precision grooming service by verified stylists.',
      price: parseJsonDouble(json['price']),
      imageAsset: 'assets/images/home/service_haircut_fade.jpg',
    );
  }
}

class BarberProfileModel extends BarberProfile {
  const BarberProfileModel({
    required super.id,
    required super.name,
    required super.rating,
    required super.availableSlot,
    super.reviewCount,
    super.roleDesignation,
    super.specialty,
    super.avatarUrl,
  });

  factory BarberProfileModel.fromJson(Map<String, dynamic> json) {
    return BarberProfileModel(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      rating: parseJsonDouble(json['rating'], 4.8),
      availableSlot: parseJsonString(
        json['availableSlot'] ?? json['shift_label'],
        '10:00 AM',
      ),
      reviewCount: parseJsonInt(json['reviewCount'], 32),
      roleDesignation: parseJsonFirstNonEmptyString([
        json['roleDesignation'],
        json['role_designation'],
        json['designation'],
      ]),
      specialty: json['specialty'] as String?,
      avatarUrl: 'assets/images/booking/stylist_julien.jpg',
    );
  }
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

  factory BookingTicketModel.fromJson(Map<String, dynamic> json) {
    return BookingTicketModel(
      bookingId: parseJsonString(
        json['bookingCode'] ?? json['bookingId'],
      ),
      qrPayload: parseJsonString(json['qrPayload']),
      studioName: parseJsonString(json['studioName']),
      serviceName: parseJsonString(json['serviceName']),
      dateLabel: parseJsonString(json['dateLabel']),
      timeSlot: parseJsonString(json['timeSlot']),
      barberName: parseJsonString(json['barberName']),
      totalAmount: parseJsonDouble(json['totalAmount'] ?? json['price']),
    );
  }
}
