import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_review.dart';

/// Detailed studio profile including active services, barbers, and reviews
/// from `GET /studios?id=...`.
class StudioDetails {
  const StudioDetails({
    required this.studio,
    required this.services,
    required this.barbers,
    this.reviews = const [],
  });

  final SalonStudio studio;
  final List<SalonServiceItem> services;
  final List<BarberProfile> barbers;
  final List<StudioReview> reviews;

  StudioDetails copyWith({
    SalonStudio? studio,
    List<SalonServiceItem>? services,
    List<BarberProfile>? barbers,
    List<StudioReview>? reviews,
  }) {
    return StudioDetails(
      studio: studio ?? this.studio,
      services: services ?? this.services,
      barbers: barbers ?? this.barbers,
      reviews: reviews ?? this.reviews,
    );
  }

  factory StudioDetails.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'] as List<dynamic>? ?? const [];
    final services = rawServices
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) =>
              SalonServiceItemModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();

    final rawStaff = json['staff'] as List<dynamic>? ?? const [];
    final barbers = rawStaff
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) =>
              BarberProfileModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();

    final rawReviews = json['reviews'] as List<dynamic>? ?? const [];
    final reviews = rawReviews
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => StudioReview.fromJson(Map<String, dynamic>.from(item)))
        .where((review) => review.rating > 0)
        .toList();

    final studioMap = Map<String, dynamic>.from(json);
    if (studioMap['starting_price'] == null &&
        studioMap['startingPrice'] == null &&
        services.isNotEmpty) {
      final minPrice = services
          .map((s) => s.price)
          .reduce((a, b) => a < b ? a : b);
      studioMap['starting_price'] = minPrice.round();
    }

    return StudioDetails(
      studio: SalonStudioModel.fromJson(studioMap),
      services: services,
      barbers: barbers,
      reviews: reviews,
    );
  }
}
