import 'package:flutter/material.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed.dart';
import 'package:naiyo/features/consumer/home/data/models/haircut_price.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed_model.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/consumer/home/data/models/promo_offer_model.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_service_price.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_details.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_review.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository.dart';

final class CustomerHomeRepositoryImpl implements CustomerHomeRepository {
  CustomerHomeRepositoryImpl({
    ApiClient? apiClient,
    this._locationService,
    this._placesService,
  }) : _api = apiClient;

  final ApiClient? _api;
  final CurrentLocationService? _locationService;
  final GooglePlacesService? _placesService;

  /// A broad search radius intended to include studios across the user's city.
  static const double defaultStudioRadiusKm = 100;
  static const double defaultOfferRadiusKm = 100;

  static const String _imgHotTowel = 'assets/images/home/offer_hot_towel.jpg';
  static const String _imgHaircutFade =
      'assets/images/home/service_haircut_fade.jpg';
  static const String _imgBeardRitual =
      'assets/images/home/service_beard_ritual.jpg';
  static const String _imgMaisonNoir =
      'assets/images/home/studio_maison_noir.jpg';
  static const String _imgAtelierLumiere =
      'assets/images/home/studio_atelier_lumiere.jpg';
  static const String _imgKronosBlade =
      'assets/images/home/studio_kronos_blade.jpg';

  static const List<SalonStudioModel> _studios = [
    SalonStudioModel(
      id: 'studio_maison_noir',
      name: 'Maison Noir Grooming',
      isVerified: true,
      rating: 4.9,
      reviewCount: 128,
      distanceKm: 0.6,
      nextSlot: '4:30 PM',
      startingPrice: 38,
      totalChairs: 4,
      availableSeats: 3,
      availableStaff: 3,
      avgHaircutPrice: 38,
      haircutPrices: [HaircutPrice(amount: 38)],
      servicePrices: [
        SalonServicePrice(id: 'srv_hc_01', name: 'Classic Haircut', amount: 38),
      ],
      subtitle: 'Precision Cuts & Signature Grooming',
      address: '142 Mercer St, SoHo, New York',
      about: 'Maison Noir Grooming blends classic barbering craft with modern skin fades, steamed towel rituals, and tailored beard sculpting in an unhurried SoHo studio.',
      imageUrl: _imgMaisonNoir,
      galleryImages: [
        _imgMaisonNoir,
        _imgHaircutFade,
        _imgBeardRitual,
        _imgHotTowel,
      ],
      categoryImages: {
        StudioCategory.haircutAndFade: _imgHaircutFade,
        StudioCategory.beardRitual: _imgBeardRitual,
        StudioCategory.hotTowel: _imgHotTowel,
      },
      categories: [
        StudioCategory.haircutAndFade,
        StudioCategory.beardRitual,
        StudioCategory.hotTowel,
      ],
      offerings: [
        SalonOffering(label: 'Haircut & Fade', icon: Icons.content_cut_rounded),
        SalonOffering(
          label: 'Beard Sculpt',
          icon: Icons.face_retouching_natural,
        ),
        SalonOffering(label: 'Hot Towel', icon: Icons.water_drop_outlined),
        SalonOffering(label: 'Scalp Detox', icon: Icons.auto_awesome_outlined),
      ],
    ),
    SalonStudioModel(
      id: 'studio_atelier_lumiere',
      name: 'Atelier Lumière',
      isVerified: false,
      rating: 4.8,
      reviewCount: 94,
      distanceKm: 1.2,
      nextSlot: '5:15 PM',
      startingPrice: 45,
      totalChairs: 3,
      availableSeats: 2,
      availableStaff: 2,
      avgHaircutPrice: 45,
      haircutPrices: [HaircutPrice(amount: 45)],
      servicePrices: [
        SalonServicePrice(id: 'srv_hc_01', name: 'Classic Haircut', amount: 45),
      ],
      subtitle: 'Editorial Styling & Botanical Care',
      address: '78 Franklin St, Tribeca, New York',
      about: 'Atelier Lumière delivers precision scissor work, textured styling, and restorative hot-towel rituals crafted by senior stylists in a sunlit Tribeca space.',
      imageUrl: _imgAtelierLumiere,
      galleryImages: [_imgAtelierLumiere, _imgHaircutFade, _imgHotTowel],
      categoryImages: {
        StudioCategory.haircutAndFade: _imgHaircutFade,
        StudioCategory.hotTowel: _imgHotTowel,
      },
      categories: [StudioCategory.haircutAndFade, StudioCategory.hotTowel],
      offerings: [
        SalonOffering(label: 'Scissor Cut', icon: Icons.content_cut_rounded),
        SalonOffering(label: 'Hair Styling', icon: Icons.brush_outlined),
        SalonOffering(label: 'Hot Towel', icon: Icons.water_drop_outlined),
        SalonOffering(label: 'Botanical Spa', icon: Icons.spa_outlined),
      ],
    ),
    SalonStudioModel(
      id: 'studio_kronos_barber',
      name: 'Kronos Beard & Blade',
      isVerified: true,
      rating: 4.7,
      reviewCount: 112,
      distanceKm: 1.8,
      nextSlot: '5:45 PM',
      startingPrice: 32,
      totalChairs: 2,
      availableSeats: 2,
      availableStaff: 1,
      avgHaircutPrice: 32,
      haircutPrices: [HaircutPrice(amount: 32)],
      servicePrices: [
        SalonServicePrice(id: 'srv_hc_01', name: 'Classic Haircut', amount: 32),
      ],
      subtitle: 'Traditional Shaves & Beard Craft',
      address: '214 Bedford Ave, Williamsburg, Brooklyn',
      about: 'Kronos Beard & Blade specializes in straight-razor shaves, sharp beard architecture, and soothing botanical facial finishes for effortless everyday sharpness.',
      imageUrl: _imgKronosBlade,
      galleryImages: [_imgKronosBlade, _imgBeardRitual, _imgHotTowel],
      categoryImages: {
        StudioCategory.beardRitual: _imgBeardRitual,
        StudioCategory.hotTowel: _imgHotTowel,
      },
      categories: [StudioCategory.beardRitual, StudioCategory.hotTowel],
      offerings: [
        SalonOffering(label: 'Beard Trim', icon: Icons.face_retouching_natural),
        SalonOffering(
          label: 'Straight Razor',
          icon: Icons.electric_bolt_rounded,
        ),
        SalonOffering(label: 'Hot Towel', icon: Icons.water_drop_outlined),
        SalonOffering(label: 'Skin Refresh', icon: Icons.auto_awesome_outlined),
      ],
    ),
  ];

  static const List<String> _suggestionCorpus = [
    'Maison Noir Grooming',
    'Atelier Lumière',
    'Kronos Beard & Blade',
    'Skin Fade & Lineup',
    'Beard Ritual',
    'Hot Towel Shave',
    'Classic Scissor Cut',
  ];

  static const List<LocationSuggestion> _indiaDefaultLocations = [
    LocationSuggestion(
      id: 'in_jaipur',
      title: 'Jaipur',
      address: 'Jaipur, Rajasthan, India',
      displayLabel: 'Jaipur',
      latitude: 26.9124,
      longitude: 75.7873,
    ),
    LocationSuggestion(
      id: 'in_bengaluru',
      title: 'Bengaluru',
      address: 'Bengaluru, Karnataka, India',
      displayLabel: 'Bengaluru',
      latitude: 12.9716,
      longitude: 77.5946,
    ),
    LocationSuggestion(
      id: 'in_mumbai',
      title: 'Mumbai',
      address: 'Mumbai, Maharashtra, India',
      displayLabel: 'Mumbai',
      latitude: 19.0760,
      longitude: 72.8777,
    ),
    LocationSuggestion(
      id: 'in_delhi',
      title: 'New Delhi',
      address: 'New Delhi, Delhi, India',
      displayLabel: 'New Delhi',
      latitude: 28.6139,
      longitude: 77.2090,
    ),
    LocationSuggestion(
      id: 'in_hyderabad',
      title: 'Hyderabad',
      address: 'Hyderabad, Telangana, India',
      displayLabel: 'Hyderabad',
      latitude: 17.3850,
      longitude: 78.4867,
    ),
    LocationSuggestion(
      id: 'in_pune',
      title: 'Pune',
      address: 'Pune, Maharashtra, India',
      displayLabel: 'Pune',
      latitude: 18.5204,
      longitude: 73.8567,
    ),
  ];

  static const List<LocationSuggestion> _locationCorpus = [
    LocationSuggestion(
      id: 'loc_jaipur',
      title: 'Jaipur, Rajasthan',
      address: 'C-Scheme & Malviya Nagar, Jaipur',
      displayLabel: 'Jaipur',
      latitude: 26.9124,
      longitude: 75.7873,
    ),
    LocationSuggestion(
      id: 'loc_golden_avenue',
      title: 'Golden Avenue',
      address: '8502 Preston Rd. Inglewood, Maine 98380',
      displayLabel: 'Golden Avenue',
      latitude: 43.9106,
      longitude: -69.8206,
    ),
    LocationSuggestion(
      id: 'loc_soho',
      title: 'SoHo, New York',
      address: '142 Mercer St, New York, NY 10012',
      displayLabel: 'SoHo, New York',
      latitude: 40.7233,
      longitude: -74.0030,
    ),
    LocationSuggestion(
      id: 'loc_williamsburg',
      title: 'Williamsburg, Brooklyn',
      address: '214 Bedford Ave, Brooklyn, NY 11249',
      displayLabel: 'Williamsburg, Brooklyn',
      latitude: 40.7145,
      longitude: -73.9614,
    ),
    LocationSuggestion(
      id: 'loc_tribeca',
      title: 'Tribeca, New York',
      address: '78 Franklin St, New York, NY 10013',
      displayLabel: 'Tribeca, New York',
      latitude: 40.7180,
      longitude: -74.0061,
    ),
  ];

  @override
  Future<Result<HomeFeed>> getHomeFeed({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    final trimmedLocation = location?.trim();
    final api = _api;
    if (api != null) {
      final coordinates = await _resolveSearchCoordinates(
        latitude: latitude,
        longitude: longitude,
        location: trimmedLocation,
      );
      if (coordinates == null) {
        return const ResultError(
          ValidationFailure(
            'Location coordinates (latitude and longitude) are required to search nearby studios.',
          ),
        );
      }

      final studiosResult = await _fetchStudiosByCoordinates(
        api,
        coordinates: coordinates,
        radiusKm: radiusKm,
      );
      return studiosResult.fold(
        onFailure: ResultError.new,
        onSuccess: (initialStudios) async {
          var studios = initialStudios;
          final effectiveRadius = radiusKm ?? defaultStudioRadiusKm;
          var resolvedLocation =
              (trimmedLocation != null && trimmedLocation.isNotEmpty)
              ? trimmedLocation
              : 'Current Location';
          var featuredOffer = PromoOfferModel.fromJson(const {});
          var offers = const <PromoOfferModel>[];

          final homeResponse = await api.get(
            ApiEndpoints.home,
            queryParameters: {
              'latitude': coordinates.latitude.toString(),
              'longitude': coordinates.longitude.toString(),
              'radius': effectiveRadius.toString(),
            },
          );
          homeResponse.fold(
            onFailure: (_) {},
            onSuccess: (envelope) {
              final homeData = HomeFeedModel.fromJson(extractApiMap(envelope));
              if ((trimmedLocation == null || trimmedLocation.isEmpty) &&
                  homeData.currentLocation.trim().isNotEmpty) {
                resolvedLocation = homeData.currentLocation.trim();
              }
              if (studios.isEmpty && homeData.studios.isNotEmpty) {
                studios = homeData.studios
                    .whereType<SalonStudioModel>()
                    .toList();
              }
            },
          );

          final offersResponse = await api.get(
            ApiEndpoints.offers,
            queryParameters: {
              'latitude': coordinates.latitude.toString(),
              'longitude': coordinates.longitude.toString(),
              'radius': defaultOfferRadiusKm.toString(),
              if (trimmedLocation != null && trimmedLocation.isNotEmpty)
                'location': trimmedLocation,
            },
          );
          offersResponse.fold(
            onFailure: (_) {},
            onSuccess: (envelope) {
              final offersData = extractApiMap(envelope);
              offers = coerceApiMapList(offersData['offers'])
                  .map(PromoOfferModel.fromJson)
                  .toList();
            },
          );

          if (studios.isEmpty &&
              trimmedLocation != null &&
              trimmedLocation.isNotEmpty) {
            studios = await _fetchStudiosByLocationFallback(
              api,
              location: trimmedLocation,
              radiusKm: effectiveRadius,
            );
          }

          return Success(
            HomeFeedModel(
              currentLocation: resolvedLocation,
              openStudiosCount: studios
                  .where((studio) => studio.isOpenNow)
                  .length,
              featuredOffer: featuredOffer,
              offers: offers,
              studios: studios,
            ),
          );
        },
      );
    }

    try {
      return Success(
        HomeFeedModel(
          currentLocation:
              (trimmedLocation != null && trimmedLocation.isNotEmpty)
              ? trimmedLocation
              : 'SoHo, New York',
          openStudiosCount: 12,
          featuredOffer: const PromoOfferModel(
            id: 'offer_naiyo15',
            eyebrow: 'First Visit Privilege',
            title: 'Complimentary\nHot Towel Ritual',
            subtitle: 'Upfront pricing ·\nZero hidden fees',
            promoCode: 'NAIYO15',
            imageUrl: _imgHotTowel,
            galleryImages: [_imgHotTowel, _imgHaircutFade, _imgBeardRitual],
            categoryImages: {
              StudioCategory.haircutAndFade: _imgHaircutFade,
              StudioCategory.beardRitual: _imgBeardRitual,
              StudioCategory.hotTowel: _imgHotTowel,
            },
          ),
          offers: const [],
          studios: _studios,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to load nearby studios: $e'));
    }
  }

  @override
  Future<Result<List<SalonStudio>>> getStudios({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    final trimmedLocation = location?.trim();
    final api = _api;
    if (api != null) {
      final coordinates = await _resolveSearchCoordinates(
        latitude: latitude,
        longitude: longitude,
        location: trimmedLocation,
      );
      if (coordinates == null) {
        return const ResultError(
          ValidationFailure(
            'Location coordinates (latitude and longitude) are required to search studios.',
          ),
        );
      }
      final result = await _fetchStudiosByCoordinates(
        api,
        coordinates: coordinates,
        radiusKm: radiusKm,
      );
      return result.fold(
        onFailure: ResultError.new,
        onSuccess: (studios) async {
          if (studios.isEmpty &&
              trimmedLocation != null &&
              trimmedLocation.isNotEmpty) {
            final fallbackStudios = await _fetchStudiosByLocationFallback(
              api,
              location: trimmedLocation,
              radiusKm: radiusKm,
            );
            if (fallbackStudios.isNotEmpty) {
              return Success<List<SalonStudio>>(fallbackStudios);
            }
          }
          return Success<List<SalonStudio>>(studios);
        },
      );
    }

    return const Success(_studios);
  }

  Future<LocationCoordinates?> _resolveSearchCoordinates({
    double? latitude,
    double? longitude,
    String? location,
  }) async {
    if (CurrentLocationService.areValidCoordinates(latitude, longitude)) {
      return LocationCoordinates(latitude: latitude!, longitude: longitude!);
    }

    final locationService = _locationService;
    if (locationService == null) {
      return null;
    }

    final trimmed = location?.trim();
    final rememberedLocation = locationService.rememberedLocation?.trim();
    final isGenericCurrentLocation =
        trimmed != null && trimmed.toLowerCase() == 'current location';
    final locationMatchesRemembered =
        trimmed == null ||
        trimmed.isEmpty ||
        isGenericCurrentLocation ||
        rememberedLocation == null ||
        rememberedLocation.isEmpty ||
        trimmed.toLowerCase() == rememberedLocation.toLowerCase();

    final remembered = locationService.rememberedCoordinates;
    if (remembered != null && locationMatchesRemembered) {
      return remembered;
    }

    if (trimmed != null && trimmed.isNotEmpty) {
      final geocoded = await locationService.resolveCoordinatesForAddress(
        trimmed,
      );
      if (geocoded != null) {
        return geocoded;
      }

      final preset = _presetCoordinatesForLocation(trimmed);
      if (preset != null) {
        await locationService.rememberCoordinates(preset);
        return preset;
      }
    }

    return locationMatchesRemembered ? remembered : null;
  }

  LocationCoordinates? _presetCoordinatesForLocation(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final suggestion in [..._indiaDefaultLocations, ..._locationCorpus]) {
      if (!suggestion.hasCoordinates) continue;
      if (suggestion.displayLabel.toLowerCase() == normalized ||
          suggestion.title.toLowerCase() == normalized) {
        return LocationCoordinates(
          latitude: suggestion.latitude!,
          longitude: suggestion.longitude!,
        );
      }
    }
    return null;
  }

  Future<Result<List<SalonStudioModel>>> _fetchStudiosByCoordinates(
    ApiClient api, {
    required LocationCoordinates coordinates,
    double? radiusKm,
  }) async {
    final response = await api.post(
      ApiEndpoints.studios,
      body: _buildLatLngSearchBody(
        coordinates: coordinates,
        radiusKm: radiusKm,
      ),
    );
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) => Success(_parseStudioModels(envelope)),
    );
  }

  Future<List<SalonStudioModel>> _fetchStudiosByLocationFallback(
    ApiClient api, {
    required String location,
    double? radiusKm,
  }) async {
    final candidates = <String>[
      location.trim(),
      if (location.contains(','))
        ...location
            .split(',')
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty),
    ];
    final seen = <String>{};
    for (final candidate in candidates) {
      final normalized = candidate.toLowerCase();
      if (normalized.isEmpty ||
          normalized == 'current location' ||
          !seen.add(normalized)) {
        continue;
      }
      final response = await api.post(
        ApiEndpoints.studios,
        body: {
          'action': 'search',
          'location': candidate,
          'radius': radiusKm ?? defaultStudioRadiusKm,
        },
      );
      var parsed = const <SalonStudioModel>[];
      response.fold(
        onFailure: (_) {},
        onSuccess: (envelope) => parsed = _parseStudioModels(envelope),
      );
      if (parsed.isNotEmpty) {
        return parsed;
      }
    }
    return const <SalonStudioModel>[];
  }

  List<SalonStudioModel> _parseStudioModels(Map<String, dynamic> envelope) {
    final parsed = <SalonStudioModel>[];
    for (final item in extractApiMapList(envelope)) {
      try {
        parsed.add(SalonStudioModel.fromJson(item));
      } catch (_) {}
    }
    return parsed;
  }

  Map<String, dynamic> _buildLatLngSearchBody({
    required LocationCoordinates coordinates,
    double? radiusKm,
  }) {
    return {
      'action': 'search',
      'latitude': coordinates.latitude,
      'longitude': coordinates.longitude,
      'radius': radiusKm ?? defaultStudioRadiusKm,
    };
  }

  @override
  Future<Result<StudioDetails>> getStudioDetails(String studioId) async {
    final api = _api;
    if (api != null) {
      final response = await api.get(
        ApiEndpoints.studios,
        queryParameters: {'id': studioId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StudioDetails.fromJson(extractApiMap(envelope))),
      );
    }

    final studio = _studios.firstWhere(
      (s) => s.id == studioId,
      orElse: () => _studios.first,
    );
    return Success(
      StudioDetails(
        studio: studio,
        services: const [],
        barbers: const [
          BarberProfile(
            id: 'barber_julien',
            name: 'Julien M.',
            rating: 4.9,
            availableSlot: '10:00 AM',
            roleDesignation: 'Master Barber',
            specialty: 'Master Fade',
          ),
          BarberProfile(
            id: 'barber_elena',
            name: 'Elena V.',
            rating: 4.8,
            availableSlot: '11:30 AM',
            roleDesignation: 'Senior Stylist',
            specialty: 'Editorial Cut',
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<StudioReview>> submitStudioReview({
    required String studioId,
    required int rating,
    required String comment,
  }) async {
    final trimmedComment = comment.trim();
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.serviceSessionFeedback,
        body: {
          'studioId': studioId,
          'rating': rating,
          'comment': trimmedComment,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StudioReview.fromJson(extractApiMap(envelope))),
      );
    }

    return Success(
      StudioReview(
        id: 'local_review_${DateTime.now().microsecondsSinceEpoch}',
        author: 'You',
        rating: rating,
        comment: trimmedComment,
        dateLabel: 'Just now',
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<Result<List<String>>> getSearchSuggestions(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return const Success([]);

    final api = _api;
    if (api != null) {
      final response = await api.get(
        ApiEndpoints.homeSuggestions,
        queryParameters: {'query': normalized},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = envelope['data'];
          if (data is List) {
            return Success(data.map((e) => e.toString()).toList());
          }
          return const Success(<String>[]);
        },
      );
    }

    try {
      final lower = normalized.toLowerCase();
      return Success(
        _suggestionCorpus
            .where((item) => item.toLowerCase().contains(lower))
            .take(5)
            .toList(),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to fetch suggestions: $e'));
    }
  }

  @override
  Future<Result<List<LocationSuggestion>>> searchLocations(String query) async {
    try {
      final trimmed = query.trim();
      final placesService = _placesService;
      if (placesService != null) {
        if (trimmed.isEmpty) {
          placesService.resetSessionToken();
          return const Success(_indiaDefaultLocations);
        }
        if (trimmed.length < 2) {
          final lower = trimmed.toLowerCase();
          return Success(
            _indiaDefaultLocations
                .where(
                  (item) =>
                      item.title.toLowerCase().contains(lower) ||
                      item.address.toLowerCase().contains(lower),
                )
                .toList(),
          );
        }
        try {
          final predictions = await placesService.autocomplete(
            trimmed,
            biasCoordinates: _locationService?.rememberedCoordinates,
          );
          return Success(predictions);
        } on GooglePlacesException catch (e) {
          return ResultError(_failureFromPlacesException(e));
        }
      }

      final corpus = <LocationSuggestion>[];
      final seenLabels = <String>{};

      for (final item in _locationCorpus) {
        final key = item.displayLabel.trim().toLowerCase();
        if (key.isEmpty || !seenLabels.add(key)) continue;
        corpus.add(item);
      }

      final normalized = trimmed.toLowerCase();
      if (normalized.isEmpty) {
        return Success(corpus);
      }
      return Success(
        corpus
            .where(
              (item) =>
                  item.title.toLowerCase().contains(normalized) ||
                  item.address.toLowerCase().contains(normalized) ||
                  item.displayLabel.toLowerCase().contains(normalized),
            )
            .toList(),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to search locations: $e'));
    }
  }

  @override
  Future<Result<LocationCoordinates>> resolveLocationCoordinates(
    LocationSuggestion suggestion,
  ) async {
    if (CurrentLocationService.areValidCoordinates(
      suggestion.latitude,
      suggestion.longitude,
    )) {
      return Success(
        LocationCoordinates(
          latitude: suggestion.latitude!,
          longitude: suggestion.longitude!,
        ),
      );
    }

    final placesService = _placesService;
    if (suggestion.isGooglePlace && placesService != null) {
      try {
        final coordinates = await placesService.fetchPlaceCoordinates(
          suggestion.placeId!,
        );
        return Success(coordinates);
      } on GooglePlacesException catch (e) {
        final geocoded = await _geocodeSuggestionFallback(suggestion);
        if (geocoded != null) {
          return Success(geocoded);
        }
        return ResultError(_failureFromPlacesException(e));
      }
    }

    final geocoded = await _geocodeSuggestionFallback(suggestion);
    if (geocoded != null) {
      return Success(geocoded);
    }

    return ResultError(
      ValidationFailure(
        'Could not determine coordinates for "${suggestion.displayLabel}".',
      ),
    );
  }

  Future<LocationCoordinates?> _geocodeSuggestionFallback(
    LocationSuggestion suggestion,
  ) async {
    final locationService = _locationService;
    if (locationService == null) return null;

    final candidates = <String>[
      if (suggestion.address.trim().isNotEmpty &&
          suggestion.title.trim().isNotEmpty &&
          !suggestion.address.toLowerCase().contains(
            suggestion.title.toLowerCase(),
          ))
        '${suggestion.title.trim()}, ${suggestion.address.trim()}',
      suggestion.title.trim(),
      suggestion.displayLabel.trim(),
    ];

    for (final candidate in candidates) {
      if (candidate.isEmpty) continue;
      final resolved = await locationService.resolveCoordinatesForAddress(
        candidate,
      );
      if (resolved != null) return resolved;
    }
    return null;
  }

  Failure _failureFromPlacesException(GooglePlacesException error) {
    if (error.code == '400' || error.code == '422') {
      return ValidationFailure(error.message, code: error.code);
    }
    return ServerFailure(error.message, code: error.code);
  }

  @override
  Future<Result<LocationSuggestion>> getCurrentLocation() async {
    try {
      final locationService = _locationService;
      if (locationService != null) {
        final options = await locationService.getCurrentLocationOptions(
          forceRefresh: true,
        );
        final coords = locationService.rememberedCoordinates;
        final city = options.firstWhere(
          (option) => option.category == 'City',
          orElse: () => options.last,
        );
        return Success(
          LocationSuggestion(
            id: 'current_gps',
            title: city.value,
            address: city.value,
            displayLabel: city.value,
            latitude: coords?.latitude,
            longitude: coords?.longitude,
          ),
        );
      }

      if (_api == null) {
        return Success(
          _locationCorpus.firstWhere(
            (loc) => loc.id == 'loc_soho',
            orElse: () => _locationCorpus.first,
          ),
        );
      }

      return const ResultError(
        ValidationFailure(
          'Location coordinates (latitude and longitude) are required.',
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to detect location: $e'));
    }
  }
}
