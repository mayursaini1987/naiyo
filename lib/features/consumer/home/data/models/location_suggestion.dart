/// Represents a selectable address or neighborhood suggestion for consumer discovery.
class LocationSuggestion {
  const LocationSuggestion({
    required this.id,
    required this.title,
    required this.address,
    String? displayLabel,
    this.placeId,
    this.placeResourceName,
    this.latitude,
    this.longitude,
    this.distanceMeters,
    this.types = const [],
  }) : displayLabel = displayLabel ?? title;

  final String id;
  final String title;
  final String address;
  final String displayLabel;
  final String? placeId;
  final String? placeResourceName;
  final double? latitude;
  final double? longitude;
  final int? distanceMeters;
  final List<String> types;

  bool get hasCoordinates => latitude != null && longitude != null;
  bool get isGooglePlace => placeId != null && placeId!.trim().isNotEmpty;
}
