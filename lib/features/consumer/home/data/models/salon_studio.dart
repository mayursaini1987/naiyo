import 'package:flutter/material.dart';
import 'package:naiyo/features/consumer/home/data/models/haircut_price.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_service_price.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';

/// Highlighted service/amenity offering shown on the Saloon Detail screen.
class SalonOffering {
  const SalonOffering({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Domain entity representing a nearby barber shop / salon studio card.
class SalonStudio {
  const SalonStudio({
    required this.id,
    required this.name,
    required this.isVerified,
    required this.rating,
    required this.distanceKm,
    required this.nextSlot,
    required this.startingPrice,
    required this.categories,
    this.availableSeats,
    this.availableStaff,
    this.avgHaircutPrice,
    this.haircutPrices = const [],
    this.servicePrices = const [],
    this.isOpenNow = true,
    this.imageUrl,
    this.galleryImages = const [],
    this.sliderImages = const [],
    this.categoryImages = const {},
    this.subtitle = '',
    this.reviewCount = 0,
    this.address = '',
    this.about = '',
    this.offerings = const [],
    this.salonCategory = 'Unisex Studio',
    this.openingDate,
    this.pincode = '',
    this.totalChairs = 1,
    this.openingTime = '',
    this.closingTime = '',
    this.amenities = const [],
    this.phone = '',
  });

  final String id;
  final String name;
  final bool isVerified;
  final double rating;
  final double distanceKm;
  final String nextSlot;
  final int startingPrice;
  final List<StudioCategory> categories;
  final int? availableSeats;
  final int? availableStaff;
  final int? avgHaircutPrice;
  final List<HaircutPrice> haircutPrices;
  final List<SalonServicePrice> servicePrices;
  final bool isOpenNow;
  final String? imageUrl;
  final List<String> galleryImages;
  final List<String> sliderImages;
  final Map<StudioCategory, String> categoryImages;
  final String subtitle;
  final int reviewCount;
  final String address;
  final String about;
  final List<SalonOffering> offerings;
  final String salonCategory;
  final String? openingDate;
  final String pincode;
  final int totalChairs;
  final String openingTime;
  final String closingTime;
  final List<String> amenities;
  final String phone;

  /// Returns the Classic Haircut price when present, otherwise the cheapest
  /// service price available for this studio.
  SalonServicePrice? getBasePriceService() {
    for (final service in servicePrices) {
      if (service.id.trim().toLowerCase() == 'srv_hc_01') {
        return service;
      }
    }
    for (final service in servicePrices) {
      if (service.name.trim().toLowerCase() == 'classic haircut') {
        return service;
      }
    }

    SalonServicePrice? cheapest;
    for (final service in servicePrices) {
      if (cheapest == null || service.amount < cheapest.amount) {
        cheapest = service;
      }
    }
    return cheapest;
  }

  /// Returns deduplicated slider images (`media_role = 'slider'`).
  /// Falls back to deduplicated [galleryImages] when [sliderImages] is empty.
  List<String> get resolvedSliderImages {
    final source = sliderImages.isNotEmpty ? sliderImages : galleryImages;
    final ordered = <String>[];
    for (final item in source) {
      final trimmed = item.trim();
      if (trimmed.isNotEmpty && !ordered.contains(trimmed)) {
        ordered.add(trimmed);
      }
    }
    return ordered;
  }

  /// Returns a deduplicated list of images ordered with the most relevant image
  /// for [selectedCategory] first.
  List<String> imagesForCategory(StudioCategory selectedCategory) {
    final ordered = <String>[];

    void addUnique(String? path) {
      if (path != null && path.isNotEmpty && !ordered.contains(path)) {
        ordered.add(path);
      }
    }

    if (selectedCategory != StudioCategory.all) {
      addUnique(categoryImages[selectedCategory]);
    }
    addUnique(imageUrl);
    for (final item in galleryImages) {
      addUnique(item);
    }
    return ordered;
  }
}
