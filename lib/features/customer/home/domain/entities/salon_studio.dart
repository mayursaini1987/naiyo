import 'package:naiyo/features/customer/home/domain/entities/studio_category.dart';

/// Domain entity representing a nearby barber shop / salon studio card.
class SalonStudio {
  const SalonStudio({
    required this.id,
    required this.name,
    required this.isVerified,
    required this.rating,
    required this.distanceMiles,
    required this.nextSlot,
    required this.startingPrice,
    required this.categories,
    this.isOpenNow = true,
    this.imageUrl,
  });

  final String id;
  final String name;
  final bool isVerified;
  final double rating;
  final double distanceMiles;
  final String nextSlot;
  final int startingPrice;
  final List<StudioCategory> categories;
  final bool isOpenNow;
  final String? imageUrl;
}
