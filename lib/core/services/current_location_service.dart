import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

final class LocationServicesDisabledException implements Exception {}

/// Reads the device's current coordinates and resolves them to a city/area.
final class CurrentLocationService {
  final Geocoding _geocoding = Geocoding();

  Future<String> getCurrentCity() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationServicesDisabledException();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );
    final placemarks = await _geocoding.placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (placemarks.isEmpty) {
      throw StateError('No address found for the current coordinates.');
    }

    final placemark = placemarks.first;
    for (final candidate in [
      placemark.locality,
      placemark.subAdministrativeArea,
      placemark.administrativeArea,
    ]) {
      final city = candidate?.trim();
      if (city != null && city.isNotEmpty) return city;
    }
    throw StateError('No city found for the current coordinates.');
  }
}
