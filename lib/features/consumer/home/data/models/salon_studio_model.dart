import 'package:flutter/material.dart';
import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';

class SalonStudioModel extends SalonStudio {
  const SalonStudioModel({
    required super.id,
    required super.name,
    required super.isVerified,
    required super.rating,
    required super.distanceMiles,
    required super.nextSlot,
    required super.startingPrice,
    required super.categories,
    super.isOpenNow,
    super.imageUrl,
    super.galleryImages,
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
  });

  static const List<SalonOffering> _defaultOfferings = [
    SalonOffering(label: 'Haircut & Fade', icon: Icons.content_cut_rounded),
    SalonOffering(label: 'Beard Sculpt', icon: Icons.face_retouching_natural),
    SalonOffering(label: 'Hot Towel', icon: Icons.water_drop_outlined),
    SalonOffering(label: 'Scalp Detox', icon: Icons.auto_awesome_outlined),
  ];

  factory SalonStudioModel.fromJson(Map<String, dynamic> json) {
    final rawCategories = (json['categories'] as List<dynamic>? ?? [])
        .whereType<String>()
        .map(
          (name) => StudioCategory.values.firstWhere(
            (c) => c.name == name,
            orElse: () => StudioCategory.all,
          ),
        )
        .toList();

    final rawGalleryList =
        (json['galleryImages'] ?? json['gallery_images']) as List<dynamic>? ??
            const [];
    final rawGallery = rawGalleryList
        .whereType<String>()
        .where((path) => path.isNotEmpty)
        .toList();

    final rawCategoryImages =
        json['categoryImages'] ?? json['category_images'];
    final parsedCategoryImages = <StudioCategory, String>{};
    if (rawCategoryImages is Map) {
      for (final entry in rawCategoryImages.entries) {
        final value = entry.value;
        if (value is! String || value.isEmpty) continue;
        for (final category in StudioCategory.values) {
          if (category.name == entry.key) {
            parsedCategoryImages[category] = value;
            break;
          }
        }
      }
    }

    final resolvedImage =
        (json['imageUrl'] ?? json['image_url'] ?? json['image_asset'])
            as String?;
    final safeImage = (resolvedImage != null && resolvedImage.isNotEmpty)
        ? resolvedImage
        : 'assets/images/home/studio_maison_noir.jpg';
    final address = parseJsonString(json['address']);
    final city = parseJsonString(json['city']);
    final rawAmenities = (json['amenities'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final rawOpeningDate = parseJsonString(
      json['openingDate'] ?? json['opening_date'],
    );

    return SalonStudioModel(
      id: parseJsonString(json['id']),
      name: parseJsonString(json['name']),
      isVerified: parseJsonBool(json['isVerified'] ?? json['is_verified']),
      rating: parseJsonDouble(json['rating']),
      distanceMiles: parseJsonDouble(
        json['distanceMiles'] ?? json['distance_miles'] ?? json['distance_km'],
      ),
      nextSlot: parseJsonString(
        json['nextSlot'] ?? json['next_slot'],
        '4:30 PM',
      ),
      startingPrice: parseJsonInt(
        json['startingPrice'] ?? json['starting_price'],
        35,
      ),
      categories: rawCategories.isNotEmpty
          ? rawCategories
          : const [
              StudioCategory.haircutAndFade,
              StudioCategory.beardRitual,
            ],
      isOpenNow: parseJsonBool(
        json['isOpenNow'] ??
            json['is_open_now'] ??
            json['is_accepting_bookings'],
        true,
      ),
      imageUrl: safeImage,
      galleryImages: rawGallery.isNotEmpty ? rawGallery : [safeImage],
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
      offerings: _defaultOfferings,
      salonCategory: parseJsonString(
        json['salonCategory'] ?? json['salon_category'],
        'Unisex Studio',
      ),
      openingDate: rawOpeningDate.isNotEmpty ? rawOpeningDate : null,
      pincode: parseJsonString(json['pincode']),
      totalChairs: parseJsonInt(json['totalChairs'] ?? json['total_chairs'], 1),
      openingTime: parseJsonString(
        json['openingTime'] ?? json['opening_time'],
      ),
      closingTime: parseJsonString(
        json['closingTime'] ?? json['closing_time'],
      ),
      amenities: rawAmenities,
    );
  }
}
