import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';

final class LocationServicesDisabledException implements Exception {}

/// GPS coordinates saved for nearby studio searches.
class LocationCoordinates {
  const LocationCoordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationCoordinates &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() =>
      'LocationCoordinates(latitude: $latitude, longitude: $longitude)';
}

/// A single reverse-geocoded location option presented to the user.
class DetectedLocationOption {
  const DetectedLocationOption({required this.category, required this.value});

  /// Granularity label such as `Street`, `Area`, `Locality`, or `City`.
  final String category;

  /// Human-readable location string shown in the picker and location field.
  final String value;
}

/// Reads the device's current coordinates and keeps location selections in memory.
class CurrentLocationService {
  CurrentLocationService({
    Geocoding? geocodingClient,
    StorageService? storageService,
    this.skipPlatformChannel = false,
  }) : _geocoding = geocodingClient,
       _storage = storageService;

  final Geocoding? _geocoding;
  final StorageService? _storage;
  final bool skipPlatformChannel;

  static const LocationCoordinates _testFallbackCoordinates =
      LocationCoordinates(latitude: 40.7233, longitude: -74.0030);

  List<DetectedLocationOption>? _cachedOptions;
  String? _rememberedLocation;
  LocationCoordinates? _rememberedCoordinates;

  /// Validates that [latitude] and [longitude] are finite geographic coordinates.
  static bool areValidCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;
    if (!latitude.isFinite || !longitude.isFinite) return false;
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Returns the active search location (user's current location) held in
  /// memory or persistent storage. This is kept separate from the profile city.
  String? get rememberedLocation {
    final inMemory = _rememberedLocation?.trim();
    if (inMemory != null && inMemory.isNotEmpty) {
      return inMemory;
    }
    final stored = _storage
        ?.readString(AppConstants.keyUserCurrentLocation)
        ?.trim();
    if (stored != null && stored.isNotEmpty) {
      _rememberedLocation = stored;
      return stored;
    }
    return null;
  }

  /// Stores the chosen current location in memory and syncs it to persistent storage.
  Future<void> rememberLocation(String location) async {
    final trimmed = location.trim();
    if (trimmed.isEmpty) return;
    _rememberedLocation = trimmed;
    await _storage?.writeString(AppConstants.keyUserCurrentLocation, trimmed);
  }

  /// Most recently saved GPS coordinates, if available.
  LocationCoordinates? get rememberedCoordinates {
    final inMemory = _rememberedCoordinates;
    if (inMemory != null) return inMemory;

    final latitude = double.tryParse(
      _storage?.readString(AppConstants.keyUserLatitude) ?? '',
    );
    final longitude = double.tryParse(
      _storage?.readString(AppConstants.keyUserLongitude) ?? '',
    );
    if (!areValidCoordinates(latitude, longitude)) {
      return null;
    }
    return _rememberedCoordinates = LocationCoordinates(
      latitude: latitude!,
      longitude: longitude!,
    );
  }

  /// Stores [coordinates] in memory and persists them for studio searches.
  Future<void> rememberCoordinates(LocationCoordinates coordinates) async {
    if (!areValidCoordinates(coordinates.latitude, coordinates.longitude)) {
      return;
    }
    _rememberedCoordinates = coordinates;
    _cachedOptions = null;
    await _storage?.writeString(
      AppConstants.keyUserLatitude,
      coordinates.latitude.toString(),
    );
    await _storage?.writeString(
      AppConstants.keyUserLongitude,
      coordinates.longitude.toString(),
    );
  }

  /// Forward-geocodes [address] to coordinates and persists them when found.
  Future<LocationCoordinates?> resolveCoordinatesForAddress(
    String address,
  ) async {
    final trimmed = address.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'current location') {
      return null;
    }
    if (skipPlatformChannel && _geocoding == null) {
      return null;
    }

    try {
      final geocoding = _geocoding ?? Geocoding();
      final locations = await geocoding.locationFromAddress(trimmed);
      for (final item in locations) {
        if (areValidCoordinates(item.latitude, item.longitude)) {
          final coordinates = LocationCoordinates(
            latitude: item.latitude,
            longitude: item.longitude,
          );
          await rememberCoordinates(coordinates);
          return coordinates;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Removes saved GPS coordinates when the user chooses a typed location.
  Future<void> clearRememberedCoordinates() async {
    _rememberedCoordinates = null;
    _cachedOptions = null;
    await _storage?.remove(AppConstants.keyUserLatitude);
    await _storage?.remove(AppConstants.keyUserLongitude);
  }

  /// Clears transient session location memory when the user signs out.
  void clearSessionMemory() {
    _rememberedLocation = null;
    _rememberedCoordinates = null;
    _cachedOptions = null;
  }

  /// Cached reverse-geocoded choices from the current session, if any.
  List<DetectedLocationOption>? get cachedOptions => _cachedOptions;

  Future<List<DetectedLocationOption>> getCurrentLocationOptions({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedOptions != null && _cachedOptions!.isNotEmpty) {
      return _cachedOptions!;
    }
    final coordinates = await getCurrentCoordinates(forceRefresh: forceRefresh);
    if (skipPlatformChannel && _geocoding == null) {
      _cachedOptions = const [
        DetectedLocationOption(category: 'City', value: 'SoHo, New York'),
      ];
      return _cachedOptions!;
    }

    try {
      final geocoding = _geocoding ?? Geocoding();
      final placemarks = await geocoding.placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );
      final options = placemarks.isEmpty
          ? const <DetectedLocationOption>[]
          : buildOptionsFromPlacemarks(placemarks);
      if (options.isNotEmpty) {
        _cachedOptions = List<DetectedLocationOption>.unmodifiable(options);
        return _cachedOptions!;
      }
    } catch (_) {
      // Keep the resolved GPS coordinates even when reverse geocoding fails.
    }

    _cachedOptions = const [
      DetectedLocationOption(category: 'City', value: 'Current Location'),
    ];
    return _cachedOptions!;
  }

  /// Gets the device's GPS position and persists it for studio searches.
  Future<LocationCoordinates> getCurrentCoordinates({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final saved = rememberedCoordinates;
      if (saved != null) return saved;
    }
    if (skipPlatformChannel) {
      await rememberCoordinates(_testFallbackCoordinates);
      return _testFallbackCoordinates;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationServicesDisabledException();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );
    final coordinates = LocationCoordinates(
      latitude: position.latitude,
      longitude: position.longitude,
    );
    await rememberCoordinates(coordinates);
    return coordinates;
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

  /// Picks the most useful human-readable label from reverse-geocoded options.
  /// Prefers the local area/neighborhood so searches target a specific locality.
  static DetectedLocationOption? pickCurrentLocationOption(
    List<DetectedLocationOption> options,
  ) {
    if (options.isEmpty) return null;
    for (final category in const ['Area', 'Locality', 'City', 'Street']) {
      for (final option in options) {
        if (option.category == category) return option;
      }
    }
    return options.first;
  }

  /// Resolves device coordinates and reverse-geocodes them into the user's
  /// current location label. When available, both coordinates and label are
  /// persisted for salon searches.
  Future<DetectedLocationOption?> detectAndRememberCurrentLocation() async {
    final options = await getCurrentLocationOptions(forceRefresh: true);
    final selected = pickCurrentLocationOption(options);
    if (selected == null) return null;
    await rememberLocation(selected.value);
    return selected;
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
      final streetCandidate =
          (thoroughfare != null &&
              subThoroughfare != null &&
              !thoroughfare.toLowerCase().contains(
                subThoroughfare.toLowerCase(),
              ))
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
