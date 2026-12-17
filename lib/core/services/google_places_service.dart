import 'dart:math';

import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/google_maps_config.dart';
import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';

/// Exception thrown when backend Google Places Autocomplete or Place Details fails.
final class GooglePlacesException implements Exception {
  const GooglePlacesException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'GooglePlacesException: $message';
}

/// Structured address components normalized by the NAIYO backend `/places/details` endpoint.
class StructuredPlaceAddress {
  const StructuredPlaceAddress({
    this.addressLine1 = '',
    this.locality = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.postalCode = '',
    this.country = '',
    this.countryCode = '',
  });

  final String addressLine1;
  final String locality;
  final String city;
  final String state;
  final String pincode;
  final String postalCode;
  final String country;
  final String countryCode;

  factory StructuredPlaceAddress.fromJson(Map<String, dynamic> json) {
    final pincode = parseJsonString(json['pincode']).trim();
    final postalCode = parseJsonString(json['postalCode']).trim();
    return StructuredPlaceAddress(
      addressLine1: parseJsonString(json['addressLine1']).trim(),
      locality: parseJsonString(json['locality']).trim(),
      city: parseJsonString(json['city']).trim(),
      state: parseJsonString(json['state']).trim(),
      pincode: pincode.isNotEmpty ? pincode : postalCode,
      postalCode: postalCode.isNotEmpty ? postalCode : pincode,
      country: parseJsonString(json['country']).trim(),
      countryCode: parseJsonString(json['countryCode']).trim(),
    );
  }
}

/// Bounding box viewport returned by `/places/details`.
class PlaceViewport {
  const PlaceViewport({required this.low, required this.high});

  final LocationCoordinates low;
  final LocationCoordinates high;
}

/// Resolved Google Place details returned by the NAIYO backend `/places/details` endpoint.
class PlaceDetails {
  const PlaceDetails({
    required this.placeId,
    this.placeResourceName = '',
    this.formattedAddress = '',
    this.shortFormattedAddress = '',
    required this.coordinates,
    this.address = const StructuredPlaceAddress(),
    this.viewport,
    this.displayName,
  });

  final String placeId;
  final String placeResourceName;
  final String formattedAddress;
  final String shortFormattedAddress;
  final LocationCoordinates coordinates;
  final StructuredPlaceAddress address;
  final PlaceViewport? viewport;
  final String? displayName;
}

/// Client for NAIYO backend Google Places Autocomplete and Place Details endpoints.
class GooglePlacesService {
  GooglePlacesService({
    required this._apiClient,
    this.regionCode = GoogleMapsConfig.defaultRegionCode,
    this.languageCode,
    this.defaultRadiusMeters = GoogleMapsConfig.defaultAutocompleteRadiusMeters,
  });

  final ApiClient _apiClient;
  final String regionCode;
  final String? languageCode;
  final double defaultRadiusMeters;
  final Random _random = Random.secure();
  String? _sessionToken;

  String _ensureSessionToken() {
    return _sessionToken ??= _generateUuidV4();
  }

  /// Resets the current Google Places billing session token.
  void resetSessionToken() {
    _sessionToken = null;
  }

  /// Queries backend `/places/autocomplete` for [query] restricted to [regionCode].
  Future<List<LocationSuggestion>> autocomplete(
    String query, {
    LocationCoordinates? biasCoordinates,
    double? radiusMeters,
    bool strictLocation = false,
    List<String>? includedPrimaryTypes,
    List<String>? includedRegionCodes,
    String? languageCode,
    String? regionCode,
    bool includeQueryPredictions = false,
    LocationCoordinates? origin,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];
    if (trimmed.runes.length > 255) {
      throw const GooglePlacesException(
        'Search input must be 255 characters or fewer.',
        code: '422',
      );
    }

    final token = _ensureSessionToken();
    final resolvedRegion = (regionCode ?? this.regionCode).trim().toUpperCase();
    final resolvedLanguage = (languageCode ?? this.languageCode)?.trim();
    final normalizedRegions = _normalizeRegionCodes(
      includedRegionCodes,
      fallbackRegion: resolvedRegion,
    );
    final normalizedTypes = (includedPrimaryTypes ?? const <String>[])
        .map((type) => type.trim())
        .where((type) => type.isNotEmpty)
        .toSet()
        .take(5)
        .toList();

    final body = <String, dynamic>{
      'input': trimmed,
      'sessionToken': token,
      if (resolvedLanguage != null && resolvedLanguage.isNotEmpty)
        'languageCode': resolvedLanguage,
      if (resolvedRegion.length == 2) 'regionCode': resolvedRegion,
      if (normalizedRegions.isNotEmpty)
        'includedRegionCodes': normalizedRegions,
      if (normalizedTypes.isNotEmpty) 'includedPrimaryTypes': normalizedTypes,
      if (includeQueryPredictions) 'includeQueryPredictions': true,
    };

    if (biasCoordinates != null &&
        CurrentLocationService.areValidCoordinates(
          biasCoordinates.latitude,
          biasCoordinates.longitude,
        )) {
      final rawRadius = radiusMeters ?? defaultRadiusMeters;
      final effectiveRadius = (rawRadius.isFinite && rawRadius > 0)
          ? rawRadius.clamp(1.0, 50000.0).toDouble()
          : GoogleMapsConfig.defaultAutocompleteRadiusMeters;
      body[strictLocation ? 'locationRestriction' : 'locationBias'] = {
        'circle': {
          'center': {
            'latitude': biasCoordinates.latitude,
            'longitude': biasCoordinates.longitude,
          },
          'radius': effectiveRadius,
        },
      };
    }

    final resolvedOrigin = origin ?? biasCoordinates;
    if (resolvedOrigin != null &&
        CurrentLocationService.areValidCoordinates(
          resolvedOrigin.latitude,
          resolvedOrigin.longitude,
        )) {
      body['origin'] = {
        'latitude': resolvedOrigin.latitude,
        'longitude': resolvedOrigin.longitude,
      };
    }

    final result = await _apiClient.post(
      ApiEndpoints.placesAutocomplete,
      body: body,
    );

    return result.fold(
      onFailure: (failure) =>
          throw GooglePlacesException(failure.message, code: failure.code),
      onSuccess: _parseAutocompleteSuggestions,
    );
  }

  /// Resolves full place details (coordinates, formatted address, and structured address)
  /// from backend `/places/details`.
  Future<PlaceDetails> fetchPlaceDetails(
    String placeId, {
    String? languageCode,
    String? regionCode,
    bool includeDisplayName = false,
  }) async {
    var trimmedId = placeId.trim();
    if (trimmedId.startsWith('places/')) {
      trimmedId = trimmedId.substring(7);
    }
    if (trimmedId.isEmpty) {
      throw const GooglePlacesException(
        'Invalid place identifier.',
        code: '422',
      );
    }

    final token = _sessionToken;
    _sessionToken = null;

    final resolvedRegion = (regionCode ?? this.regionCode).trim().toUpperCase();
    final resolvedLanguage = (languageCode ?? this.languageCode)?.trim();
    final queryParams = <String, String>{
      'placeId': trimmedId,
      if (token != null && token.isNotEmpty) 'sessionToken': token,
      if (resolvedLanguage != null && resolvedLanguage.isNotEmpty)
        'languageCode': resolvedLanguage,
      if (resolvedRegion.length == 2) 'regionCode': resolvedRegion,
      if (includeDisplayName) 'includeDisplayName': 'true',
    };

    final result = await _apiClient.get(
      ApiEndpoints.placesDetails,
      queryParameters: queryParams,
    );

    return result.fold(
      onFailure: (failure) =>
          throw GooglePlacesException(failure.message, code: failure.code),
      onSuccess: (envelope) =>
          _parsePlaceDetails(envelope, fallbackId: trimmedId),
    );
  }

  /// Resolves geographic coordinates for a Google Place [placeId] via `/places/details`.
  Future<LocationCoordinates> fetchPlaceCoordinates(String placeId) async {
    final details = await fetchPlaceDetails(placeId);
    return details.coordinates;
  }

  List<LocationSuggestion> _parseAutocompleteSuggestions(
    Map<String, dynamic> envelope,
  ) {
    final data = extractApiMap(envelope);
    final rawSuggestions = data['suggestions'] as List<dynamic>? ?? const [];
    final results = <LocationSuggestion>[];

    for (final item in rawSuggestions) {
      if (item is! Map) continue;
      final placeId = parseJsonString(item['placeId']).trim();
      if (placeId.isEmpty) continue;

      final description = parseJsonString(item['description']).trim();
      final mainText = parseJsonString(item['mainText']).trim();
      final secondaryText = parseJsonString(item['secondaryText']).trim();

      final title = mainText.isNotEmpty ? mainText : description;
      if (title.isEmpty) continue;
      final address = secondaryText.isNotEmpty
          ? secondaryText
          : (description.isNotEmpty ? description : title);

      final rawDistance = item['distanceMeters'];
      final distanceMeters = rawDistance is num
          ? rawDistance.toInt()
          : int.tryParse(rawDistance?.toString() ?? '');
      final rawTypes = item['types'];
      final types = rawTypes is List
          ? rawTypes.whereType<String>().toList()
          : const <String>[];
      final resourceName = parseJsonString(item['placeResourceName']).trim();

      results.add(
        LocationSuggestion(
          id: 'gplace_$placeId',
          title: title,
          address: address,
          displayLabel: title,
          placeId: placeId,
          placeResourceName: resourceName.isEmpty ? null : resourceName,
          distanceMeters: distanceMeters,
          types: types,
        ),
      );
    }

    return results;
  }

  PlaceDetails _parsePlaceDetails(
    Map<String, dynamic> envelope, {
    required String fallbackId,
  }) {
    final data = extractApiMap(envelope);
    final lat = _parseDouble(data['latitude']);
    final lng = _parseDouble(data['longitude']);
    if (!CurrentLocationService.areValidCoordinates(lat, lng)) {
      throw const GooglePlacesException(
        'Selected place returned invalid coordinates.',
      );
    }

    final rawAddress = data['address'];
    final structured = rawAddress is Map
        ? StructuredPlaceAddress.fromJson(
            Map<String, dynamic>.from(rawAddress),
          )
        : const StructuredPlaceAddress();

    final viewport = _parseViewport(data['viewport']);
    final resolvedId = parseJsonString(data['placeId'], fallbackId).trim();
    final effectiveId = resolvedId.isEmpty ? fallbackId : resolvedId;
    final resourceName = parseJsonString(
      data['placeResourceName'],
      'places/$effectiveId',
    ).trim();
    final displayName = parseJsonString(data['displayName']).trim();

    return PlaceDetails(
      placeId: effectiveId,
      placeResourceName: resourceName,
      formattedAddress: parseJsonString(data['formattedAddress']).trim(),
      shortFormattedAddress: parseJsonString(
        data['shortFormattedAddress'],
      ).trim(),
      coordinates: LocationCoordinates(latitude: lat!, longitude: lng!),
      address: structured,
      viewport: viewport,
      displayName: displayName.isEmpty ? null : displayName,
    );
  }

  static PlaceViewport? _parseViewport(Object? raw) {
    if (raw is! Map) return null;
    final lowMap = raw['low'];
    final highMap = raw['high'];
    if (lowMap is! Map || highMap is! Map) return null;
    final lowLat = _parseDouble(lowMap['latitude']);
    final lowLng = _parseDouble(lowMap['longitude']);
    final highLat = _parseDouble(highMap['latitude']);
    final highLng = _parseDouble(highMap['longitude']);
    if (!CurrentLocationService.areValidCoordinates(lowLat, lowLng) ||
        !CurrentLocationService.areValidCoordinates(highLat, highLng)) {
      return null;
    }
    return PlaceViewport(
      low: LocationCoordinates(latitude: lowLat!, longitude: lowLng!),
      high: LocationCoordinates(latitude: highLat!, longitude: highLng!),
    );
  }

  static double? _parseDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw == null) return null;
    return double.tryParse(raw.toString());
  }

  static List<String> _normalizeRegionCodes(
    List<String>? explicit, {
    required String fallbackRegion,
  }) {
    if (explicit != null) {
      return explicit
          .map((code) => code.trim().toLowerCase())
          .where((code) => code.length == 2)
          .toSet()
          .take(15)
          .toList();
    }
    final fallback = fallbackRegion.trim().toLowerCase();
    return fallback.length == 2 ? [fallback] : const [];
  }

  String _generateUuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}
