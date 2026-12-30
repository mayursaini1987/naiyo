import 'dart:convert';

import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/home/data/models/haircut_price.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_service_price.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';

class SalonStudioModel extends SalonStudio {
  const SalonStudioModel({
    required super.id,
    required super.name,
    required super.isVerified,
    required super.rating,
    required super.distanceKm,
    required super.nextSlot,
    required super.startingPrice,
    required super.categories,
    super.availableSeats,
    super.availableStaff,
    super.avgHaircutPrice,
    super.haircutPrices,
    super.servicePrices,
    super.isOpenNow,
    super.imageUrl,
    super.galleryImages,
    super.sliderImages,
    super.categoryImages,
    super.subtitle,
    super.reviewCount,
    super.address,
    super.about,
    super.offerings,
    super.salonCategory,
    super.openingDate,
    super.pincode,
    super.totalChairs,
    super.openingTime,
    super.closingTime,
    super.amenities,
    super.phone,
  });

  static List<String> _parseStringList(Object? raw) {
    if (raw is List) {
      return raw
          .map((item) => item?.toString().trim() ?? '')
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (raw is Map) {
      return raw.values
          .map((item) => item?.toString().trim() ?? '')
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return const [];
      if (trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            return _parseStringList(decoded);
          }
        } catch (_) {}
      }
      return trimmed
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static StudioCategory _parseCategory(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final category in StudioCategory.values) {
      if (category.name.toLowerCase() == normalized ||
          category.label.toLowerCase() == normalized) {
        return category;
      }
    }
    return StudioCategory.all;
  }

  factory SalonStudioModel.fromJson(Map<String, dynamic> json) {
    final rawCategories = _parseStringList(json['categories'])
        .map(_parseCategory)
        .toList();

    final rawGallery = _parseStringList(
      json['galleryImages'] ?? json['gallery_images'],
    );
    final rawSliderImages = _parseStringList(
      json['sliderImages'] ?? json['slider_images'],
    );
    final dedupedSliderImages = <String>[];
    for (final item in rawSliderImages) {
      if (!dedupedSliderImages.contains(item)) {
        dedupedSliderImages.add(item);
      }
    }

    final rawCategoryImages = json['categoryImages'] ?? json['category_images'];
    final parsedCategoryImages = <StudioCategory, String>{};
    if (rawCategoryImages is Map) {
      for (final entry in rawCategoryImages.entries) {
        final value = entry.value?.toString().trim() ?? '';
        if (value.isEmpty) continue;
        final key = entry.key?.toString() ?? '';
        for (final category in StudioCategory.values) {
          if (category.name == key || category.label == key) {
            parsedCategoryImages[category] = value;
            break;
          }
        }
      }
    }

    final resolvedImage = parseJsonString(
      json['imageUrl'] ?? json['image_url'] ?? json['image_asset'],
    ).trim();
    final safeImage = resolvedImage;
    final address = parseJsonString(json['address'] ?? json['full_address']);
    final city = parseJsonString(json['city']);
    final rawAmenities = _parseStringList(json['amenities']);
    final rawOpeningDate = parseJsonString(
      json['openingDate'] ?? json['opening_date'],
    );

    final rawDistanceKm = json['distanceKm'] ?? json['distance_km'];
    final rawDistanceMiles = json['distanceMiles'] ?? json['distance_miles'];
    final distanceKm = rawDistanceKm != null
        ? parseJsonDouble(rawDistanceKm)
        : parseJsonDouble(rawDistanceMiles) * 1.609344;
    final rawAvgHaircut =
        json['avgHaircutPrice'] ??
        json['avg_haircut_price'] ??
        json['average_haircut_price'] ??
        json['avg_haircut_cost'];
    final rawAvailableSeats = json['availableSeats'] ?? json['available_seats'];
    final rawAvailableStaff = json['availableStaff'] ?? json['available_staff'];
    final rawServices = json['services'];
    final haircutPrices = <HaircutPrice>[];
    final servicePrices = <SalonServicePrice>[];
    if (rawServices is List) {
      for (final service in rawServices.whereType<Map>()) {
        final serviceJson = Map<String, dynamic>.from(service);
        final servicePrice = SalonServicePrice.fromJson(serviceJson);
        if (servicePrice != null) servicePrices.add(servicePrice);

        final price = HaircutPrice.fromService(serviceJson);
        if (price != null) haircutPrices.add(price);
      }
    }

    return SalonStudioModel(
      id: parseJsonString(json['id'] ?? json['studio_id'] ?? json['salon_id']),
      name: parseJsonString(
        json['name'] ?? json['studio_name'] ?? json['salon_name'],
      ),
      isVerified: parseJsonBool(json['isVerified'] ?? json['is_verified']),
      rating: parseJsonDouble(json['rating']),
      distanceKm: distanceKm,
      nextSlot: parseJsonString(json['nextSlot'] ?? json['next_slot']),
      startingPrice: parseJsonInt(
        json['startingPrice'] ?? json['starting_price'] ?? json['min_price'],
      ),
      categories: rawCategories.isNotEmpty
          ? rawCategories
          : const [StudioCategory.haircutAndFade, StudioCategory.beardRitual],
      availableSeats: rawAvailableSeats == null
          ? null
          : parseJsonInt(rawAvailableSeats),
      availableStaff: rawAvailableStaff == null
          ? null
          : parseJsonInt(rawAvailableStaff),
      avgHaircutPrice: rawAvgHaircut == null
          ? null
          : parseJsonInt(rawAvgHaircut),
      haircutPrices: haircutPrices,
      servicePrices: servicePrices,
      isOpenNow: parseJsonBool(
        json['isOpenNow'] ??
            json['is_open_now'] ??
            json['is_accepting_bookings'],
        true,
      ),
      imageUrl: safeImage,
      galleryImages: rawGallery,
      sliderImages: dedupedSliderImages,
      categoryImages: parsedCategoryImages,
      subtitle: parseJsonString(
        json['subtitle'],
        city.isNotEmpty ? '$city · Signature Grooming' : 'Signature Grooming',
      ),
      reviewCount: parseJsonInt(json['reviewCount'] ?? json['review_count']),
      address: address,
      about: parseJsonString(
        json['about'],
        address.isNotEmpty
            ? 'Located at $address with verified stylists and upfront pricing.'
            : 'Verified NAIYO grooming studio with upfront pricing.',
      ),
      salonCategory: parseJsonString(
        json['salonCategory'] ?? json['salon_category'],
        'Unisex Studio',
      ),
      openingDate: rawOpeningDate.isNotEmpty ? rawOpeningDate : null,
      pincode: parseJsonString(json['pincode']),
      totalChairs: parseJsonInt(json['totalChairs'] ?? json['total_chairs'], 1),
      openingTime: parseJsonString(json['openingTime'] ?? json['opening_time']),
      closingTime: parseJsonString(json['closingTime'] ?? json['closing_time']),
      amenities: rawAmenities,
      phone: parseJsonString(
        json['phone'] ??
            json['phoneNumber'] ??
            json['phone_number'] ??
            json['contactNumber'] ??
            json['contact_number'] ??
            json['mobile'],
      ),
    );
  }
}
