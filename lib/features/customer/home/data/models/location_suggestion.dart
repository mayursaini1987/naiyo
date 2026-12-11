/// Represents a selectable address or neighborhood suggestion for customer discovery.
class LocationSuggestion {
  const LocationSuggestion({
    required this.id,
    required this.title,
    required this.address,
    String? displayLabel,
  }) : displayLabel = displayLabel ?? title;

  final String id;
  final String title;
  final String address;
  final String displayLabel;
}
