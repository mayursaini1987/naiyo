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
    super.category,
    super.subCategory,
    super.imageAsset,
  });

  factory SalonServiceItemModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackImageUrl,
  }) {
    final desc = parseJsonString(json['description']);
    final category =
        parseJsonFirstNonEmptyString([
          json['category'],
          json['categoryName'],
          json['category_name'],
          json['masterCategoryName'],
          json['master_category_name'],
        ]) ??
        '';
    final resolvedCategory = category.isNotEmpty ? category : 'Studio Service';
    final resolvedSubCategory =
        parseJsonFirstNonEmptyString([
          json['subCategory'],
          json['sub_category'],
          json['subcategory'],
          json['subcategoryName'],
          json['subcategory_name'],
          json['subCategoryName'],
          json['sub_category_name'],
          json['masterSubcategoryName'],
          json['master_subcategory_name'],
        ]) ??
        '';
    final resolvedImage = parseJsonFirstNonEmptyString([
      json['imageUrl'],
      json['image_url'],
      json['imageAsset'],
      json['image_asset'],
      json['thumbnail'],
      json['photoUrl'],
      json['photo_url'],
      fallbackImageUrl,
    ]);
    return SalonServiceItemModel(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      durationMinutes: parseJsonInt(
        json['durationMinutes'] ?? json['duration_minutes'],
        30,
      ),
      shortTagline: resolvedCategory,
      fullDescription: desc.isNotEmpty
          ? desc
          : 'Precision grooming service by verified stylists.',
      price: parseJsonDouble(json['price']),
      category: resolvedCategory,
      subCategory: resolvedSubCategory,
      imageAsset: resolvedImage,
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
    super.experienceYears,
    super.bio,
    super.isOnFloor,
    super.isVerified,
  });

  factory BarberProfileModel.fromJson(Map<String, dynamic> json) {
    final avatarUrl = parseJsonFirstNonEmptyString([
      json['avatarUrl'],
      json['avatar_url'],
      json['photoUrl'],
      json['photo_url'],
      json['profilePhotoUrl'],
      json['profile_photo_url'],
      json['imageUrl'],
      json['image_url'],
    ]);
    final rawExperience = json['experienceYears'] ?? json['experience_years'];
    final experienceYears =
        rawExperience == null ? null : parseJsonInt(rawExperience, 0);
    final isIdVerified = parseJsonBool(
      json['isIdVerified'] ?? json['is_id_verified'],
      false,
    );
    final isSelfieVerified = parseJsonBool(
      json['isSelfieVerified'] ?? json['is_selfie_verified'],
      false,
    );
    final isVerified = parseJsonBool(
      json['isVerified'] ?? json['is_verified'],
      isIdVerified && isSelfieVerified,
    );
    return BarberProfileModel(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      rating: parseJsonDouble(json['rating'], 0.0),
      availableSlot: parseJsonString(
        json['availableSlot'] ??
            json['available_slot'] ??
            json['shiftLabel'] ??
            json['shift_label'],
      ),
      reviewCount: parseJsonInt(
        json['reviewCount'] ??
            json['review_count'] ??
            json['reviewsCount'] ??
            json['reviews_count'],
        0,
      ),
      roleDesignation: parseJsonFirstNonEmptyString([
        json['roleDesignation'],
        json['role_designation'],
        json['designation'],
        json['role'],
      ]),
      specialty: parseJsonFirstNonEmptyString([
        json['specialty'],
        json['speciality'],
      ]),
      avatarUrl: avatarUrl,
      experienceYears: experienceYears,
      bio: parseJsonFirstNonEmptyString([
        json['bio'],
        json['about'],
        json['description'],
      ]),
      isOnFloor: parseJsonBool(
        json['isOnFloor'] ?? json['is_on_floor'],
        false,
      ),
      isVerified: isVerified,
    );
  }
}

class BookingDateOptionModel extends BookingDateOption {
  const BookingDateOptionModel({
    required super.id,
    required super.topLabel,
    required super.dateLabel,
    super.fullDateLabel,
    super.isoDate,
    super.availableSlotsCount,
    super.isBlocked,
    super.nextAvailableSlot,
  });

  factory BookingDateOptionModel.fromJson(Map<String, dynamic> json) {
    final isoDate = parseJsonFirstNonEmptyString([
      json['date'],
      json['isoDate'],
    ]);
    final id = parseJsonString(
      json['id'],
      isoDate != null ? 'date_$isoDate' : '',
    );
    return BookingDateOptionModel(
      id: id,
      topLabel: parseJsonString(json['topLabel'] ?? json['top_label']),
      dateLabel: parseJsonString(json['dateLabel'] ?? json['date_label']),
      fullDateLabel: parseJsonFirstNonEmptyString([
        json['fullDateLabel'],
        json['full_date_label'],
      ]),
      isoDate: isoDate,
      availableSlotsCount: json['availableSlotsCount'] == null
          ? null
          : parseJsonInt(json['availableSlotsCount'], 0),
      isBlocked: parseJsonBool(json['isBlocked'], false),
      nextAvailableSlot: parseJsonFirstNonEmptyString([
        json['nextAvailableSlot'],
      ]),
    );
  }
}

class BookingTimeSlotOptionModel extends BookingTimeSlotOption {
  const BookingTimeSlotOptionModel({
    required super.time,
    super.isAvailable,
    super.isBlocked,
    super.isBooked,
    super.isPast,
    super.remainingCapacity,
    super.status,
    super.blockReason,
  });

  factory BookingTimeSlotOptionModel.fromJson(Map<String, dynamic> json) {
    final status = parseJsonString(json['status'], 'available').toLowerCase();
    return BookingTimeSlotOptionModel(
      time: parseJsonString(json['time'] ?? json['slot'] ?? json['timeSlot']),
      isAvailable: parseJsonBool(json['isAvailable'], status == 'available'),
      isBlocked: parseJsonBool(json['isBlocked'], status == 'blocked'),
      isBooked: parseJsonBool(json['isBooked'], status == 'booked'),
      isPast: parseJsonBool(json['isPast'], status == 'past'),
      remainingCapacity: parseJsonInt(json['remainingCapacity'], 1),
      status: status,
      blockReason: parseJsonFirstNonEmptyString([json['blockReason']]),
    );
  }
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
    super.slotOptions,
    super.selectedDateIso,
    super.nextAvailableSlotLabel,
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
