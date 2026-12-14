import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

final class LocationServicesDisabledException implements Exception {}

/// A single reverse-geocoded location option presented to the user.
class DetectedLocationOption {
  const DetectedLocationOption({
    required this.category,
    required this.value,
  });

  /// Granularity label such as `Street`, `Area`, `Locality`, or `City`.
  final String category;

  /// Human-readable location string shown in the picker and location field.
  final String value;
}

/// Reads the device's current coordinates and resolves them to location options.
class CurrentLocationService {
  CurrentLocationService({Geocoding? geocodingClient})
      : _geocoding = geocodingClient;

  final Geocoding? _geocoding;

  Future<List<DetectedLocationOption>> getCurrentLocationOptions() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationServicesDisabledException();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );
    final geocoding = _geocoding ?? Geocoding();
    final placemarks = await geocoding.placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (placemarks.isEmpty) {
      throw StateError('No address found for the current coordinates.');
    }

    final options = buildOptionsFromPlacemarks(placemarks);
    if (options.isEmpty) {
      throw StateError(
        'No location details found for the current coordinates.',
      );
    }
    return options;
  }

  Future<String> getCurrentCity() async {
    final options = await getCurrentLocationOptions();
    for (final option in options) {
      if (option.category == 'City') {
        return option.value;
      }
    }
    return options.last.value;
  }

  /// Extracts deduplicated Street, Area, Locality, and City choices from [placemarks].
  static List<DetectedLocationOption> buildOptionsFromPlacemarks(
    List<Placemark> placemarks,
  ) {
    final options = <DetectedLocationOption>[];
    final seen = <String>{};

    void addOption(String category, String? rawValue) {
      final cleaned = _cleanPart(rawValue);
      if (cleaned == null) return;
      if (seen.add(cleaned.toLowerCase())) {
        options.add(DetectedLocationOption(category: category, value: cleaned));
      }
    }

    for (final placemark in placemarks) {
      final thoroughfare = _cleanPart(placemark.thoroughfare);
      final subThoroughfare = _cleanPart(placemark.subThoroughfare);
      final streetFallback = _extractStreetName(placemark.street);
      final streetCandidate = (thoroughfare != null &&
              subThoroughfare != null &&
              !thoroughfare
                  .toLowerCase()
                  .contains(subThoroughfare.toLowerCase()))
          ? '$subThoroughfare $thoroughfare'
          : (thoroughfare ?? streetFallback);

      final areaCandidate = _cleanPart(placemark.subLocality);
      final localityCandidate = _cleanPart(placemark.locality);
      final districtCandidate = _cleanPart(placemark.subAdministrativeArea);
      final stateCandidate = _cleanPart(placemark.administrativeArea);

      addOption('Street', streetCandidate);
      addOption('Area', areaCandidate);

      if (localityCandidate != null &&
          districtCandidate != null &&
          localityCandidate.toLowerCase() != districtCandidate.toLowerCase()) {
        addOption('Locality', localityCandidate);
        addOption('City', districtCandidate);
      } else if (localityCandidate != null) {
        if (areaCandidate != null &&
            areaCandidate.toLowerCase() != localityCandidate.toLowerCase()) {
          addOption('Locality', '$areaCandidate, $localityCandidate');
        }
        addOption('City', localityCandidate);
      } else if (districtCandidate != null) {
        addOption('City', districtCandidate);
      } else if (stateCandidate != null) {
        addOption('City', stateCandidate);
      }
    }

    const categoryOrder = {'Street': 0, 'Area': 1, 'Locality': 2, 'City': 3};
    options.sort(
      (a, b) => (categoryOrder[a.category] ?? 99).compareTo(
        categoryOrder[b.category] ?? 99,
      ),
    );
    return options;
  }

  static String? _cleanPart(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.toLowerCase() == 'unnamed road') return null;
    if (RegExp(r'^[A-Z0-9]{4,}\+[A-Z0-9]{2,}$').hasMatch(trimmed)) {
      return null;
    }
    return trimmed;
  }

  static String? _extractStreetName(String? rawStreet) {
    final cleaned = _cleanPart(rawStreet);
    if (cleaned == null) return null;
    if (!cleaned.contains(',')) return cleaned;
    final parts = cleaned
        .split(',')
        .map(_cleanPart)
        .whereType<String>()
        .toList();
    if (parts.isEmpty) return null;
    if (parts.length >= 2 &&
        RegExp(r'^\d+[A-Za-z/-]*$').hasMatch(parts.first)) {
      return '${parts[0]}, ${parts[1]}';
    }
    return parts.first;
  }
}
