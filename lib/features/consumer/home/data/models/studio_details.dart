import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';

/// Detailed studio profile including active services and barbers from `GET /studios?id=...`.
class StudioDetails {
  const StudioDetails({
    required this.studio,
    required this.services,
    required this.barbers,
  });

  final SalonStudio studio;
  final List<SalonServiceItem> services;
  final List<BarberProfile> barbers;

  factory StudioDetails.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'] as List<dynamic>? ?? const [];
    final services = rawServices
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) => SalonServiceItemModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    final rawStaff = json['staff'] as List<dynamic>? ?? const [];
    final barbers = rawStaff
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) => BarberProfileModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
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
    );
  }
}
