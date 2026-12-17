/// Default region and location-bias configuration for NAIYO backend Google Places requests.
abstract final class GoogleMapsConfig {
  /// Restricts Google Places Autocomplete predictions to India by default.
  static const String defaultRegionCode = 'in';

  /// Default location-bias radius in meters (backend permits > 0 and <= 50000).
  static const double defaultAutocompleteRadiusMeters = 50000.0;
}
