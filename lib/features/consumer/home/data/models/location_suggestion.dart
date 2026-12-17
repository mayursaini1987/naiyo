/// Represents a selectable address or neighborhood suggestion for consumer discovery.
class LocationSuggestion {
  const LocationSuggestion({
    required this.id,
    required this.title,
    required this.address,
    String? displayLabel,
    this.latitude,
    this.longitude,
  }) : displayLabel = displayLabel ?? title;

  final String id;
  final String title;
  final String address;
  final String displayLabel;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;
}
