import 'package:flutter/material.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/data/models/barber_profile.dart';
import 'package:naiyo/features/customer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/features/customer/home/data/models/home_feed.dart';
import 'package:naiyo/features/customer/home/data/models/home_feed_model.dart';
import 'package:naiyo/features/customer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/customer/home/data/models/promo_offer_model.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';
import 'package:naiyo/features/customer/home/data/models/studio_details.dart';
import 'package:naiyo/features/customer/home/data/repository/customer_home_repository.dart';

final class CustomerHomeRepositoryImpl implements CustomerHomeRepository {
  CustomerHomeRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;
  List<LocationSuggestion>? _cachedStudioLocations;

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
      distanceMiles: 0.4,
      nextSlot: '4:30 PM',
      startingPrice: 38,
      subtitle: 'Precision Cuts & Signature Grooming',
      address: '142 Mercer St, SoHo, New York',
      about:
          'Maison Noir Grooming blends classic barbering craft with modern skin fades, steamed towel rituals, and tailored beard sculpting in an unhurried SoHo studio.',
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
        SalonOffering(label: 'Beard Sculpt', icon: Icons.face_retouching_natural),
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
      distanceMiles: 0.7,
      nextSlot: '5:15 PM',
      startingPrice: 45,
      subtitle: 'Editorial Styling & Botanical Care',
      address: '78 Franklin St, Tribeca, New York',
      about:
          'Atelier Lumière delivers precision scissor work, textured styling, and restorative hot-towel rituals crafted by senior stylists in a sunlit Tribeca space.',
      imageUrl: _imgAtelierLumiere,
      galleryImages: [
        _imgAtelierLumiere,
        _imgHaircutFade,
        _imgHotTowel,
      ],
      categoryImages: {
        StudioCategory.haircutAndFade: _imgHaircutFade,
        StudioCategory.hotTowel: _imgHotTowel,
      },
      categories: [
        StudioCategory.haircutAndFade,
        StudioCategory.hotTowel,
      ],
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
      distanceMiles: 1.1,
      nextSlot: '5:45 PM',
      startingPrice: 32,
      subtitle: 'Traditional Shaves & Beard Craft',
      address: '214 Bedford Ave, Williamsburg, Brooklyn',
      about:
          'Kronos Beard & Blade specializes in straight-razor shaves, sharp beard architecture, and soothing botanical facial finishes for effortless everyday sharpness.',
      imageUrl: _imgKronosBlade,
      galleryImages: [
        _imgKronosBlade,
        _imgBeardRitual,
        _imgHotTowel,
      ],
      categoryImages: {
        StudioCategory.beardRitual: _imgBeardRitual,
        StudioCategory.hotTowel: _imgHotTowel,
      },
      categories: [
        StudioCategory.beardRitual,
        StudioCategory.hotTowel,
      ],
      offerings: [
        SalonOffering(label: 'Beard Trim', icon: Icons.face_retouching_natural),
        SalonOffering(label: 'Straight Razor', icon: Icons.electric_bolt_rounded),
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

  static const List<LocationSuggestion> _locationCorpus = [
    LocationSuggestion(
      id: 'loc_jaipur',
      title: 'Jaipur, Rajasthan',
      address: 'C-Scheme & Malviya Nagar, Jaipur',
      displayLabel: 'Jaipur',
    ),
    LocationSuggestion(
      id: 'loc_golden_avenue',
      title: 'Golden Avenue',
      address: '8502 Preston Rd. Inglewood, Maine 98380',
      displayLabel: 'Golden Avenue',
    ),
    LocationSuggestion(
      id: 'loc_soho',
      title: 'SoHo, New York',
      address: '142 Mercer St, New York, NY 10012',
      displayLabel: 'SoHo, New York',
    ),
    LocationSuggestion(
      id: 'loc_williamsburg',
      title: 'Williamsburg, Brooklyn',
      address: '214 Bedford Ave, Brooklyn, NY 11249',
      displayLabel: 'Williamsburg, Brooklyn',
    ),
    LocationSuggestion(
      id: 'loc_tribeca',
      title: 'Tribeca, New York',
      address: '78 Franklin St, New York, NY 10013',
      displayLabel: 'Tribeca, New York',
    ),
  ];

  @override
  Future<Result<HomeFeed>> getHomeFeed({String? location}) async {
    final api = _api;
    if (api != null) {
      final trimmedLocation = location?.trim();
      final response = await api.get(
        ApiEndpoints.home,
        queryParameters: (trimmedLocation != null && trimmedLocation.isNotEmpty)
            ? {'location': trimmedLocation}
            : null,
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) async {
          var feed = HomeFeedModel.fromJson(extractApiMap(envelope));
          // Retry with primary city token when composite label (e.g. "Jaipur, Rajasthan")
          // does not match `studios.city LIKE ?`.
          if (feed.studios.isEmpty &&
              trimmedLocation != null &&
              trimmedLocation.contains(',')) {
            final cityToken = trimmedLocation.split(',').first.trim();
            if (cityToken.isNotEmpty) {
              final retry = await api.get(
                ApiEndpoints.home,
                queryParameters: {'location': cityToken},
              );
              retry.fold(
                onFailure: (_) {},
                onSuccess: (retryEnvelope) {
                  final retryFeed = HomeFeedModel.fromJson(
                    extractApiMap(retryEnvelope),
                  );
                  if (retryFeed.studios.isNotEmpty) {
                    feed = HomeFeedModel(
                      currentLocation: trimmedLocation,
                      openStudiosCount: retryFeed.openStudiosCount,
                      featuredOffer: retryFeed.featuredOffer,
                      studios: retryFeed.studios,
                    );
                  }
                },
              );
            }
          }
          return Success(feed);
        },
      );
    }

    try {
      return Success(
        HomeFeedModel(
          currentLocation: location ?? 'SoHo, New York',
          openStudiosCount: 12,
          featuredOffer: const PromoOfferModel(
            id: 'offer_naiyo15',
            eyebrow: 'First Visit Privilege',
            title: 'Complimentary\nHot Towel Ritual',
            subtitle: 'Upfront pricing ·\nZero hidden fees',
            promoCode: 'NAIYO15',
            imageUrl: _imgHotTowel,
            galleryImages: [
              _imgHotTowel,
              _imgHaircutFade,
              _imgBeardRitual,
            ],
            categoryImages: {
              StudioCategory.haircutAndFade: _imgHaircutFade,
              StudioCategory.beardRitual: _imgBeardRitual,
              StudioCategory.hotTowel: _imgHotTowel,
            },
          ),
          studios: _studios,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to load nearby studios: $e'));
    }
  }

  @override
  Future<Result<List<SalonStudio>>> getStudios({String? location}) async {
    final api = _api;
    if (api != null) {
      final trimmedLocation = location?.trim();
      final response = await api.get(
        ApiEndpoints.studios,
        queryParameters: (trimmedLocation != null && trimmedLocation.isNotEmpty)
            ? {'location': trimmedLocation}
            : null,
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final studios = extractApiMapList(envelope)
              .map(SalonStudioModel.fromJson)
              .toList();
          return Success(studios);
        },
      );
    }

    final normalized = location?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) {
      return const Success(_studios);
    }
    return Success(
      _studios
          .where(
            (s) =>
                s.address.toLowerCase().contains(normalized) ||
                s.name.toLowerCase().contains(normalized),
          )
          .toList(),
    );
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
        services: const [
          SalonServiceItem(
            id: 'srv_atelier_cut_beard',
            name: 'Atelier Cut & Beard',
            durationMinutes: 45,
            shortTagline: 'Shear cut & hot towel razor',
            fullDescription: 'Precision shear cut & hot towel razor finish.',
            price: 48,
          ),
          SalonServiceItem(
            id: 'srv_signature_skin_fade',
            name: 'Signature Skin Fade',
            durationMinutes: 35,
            shortTagline: 'Zero-gap fade & scalp wash',
            fullDescription: 'Zero-gap fade with clarifying scalp wash.',
            price: 38,
          ),
        ],
        barbers: const [
          BarberProfile(
            id: 'barber_julien',
            name: 'Julien M.',
            rating: 4.9,
            availableSlot: '10:00 AM',
            specialty: 'Master Fade',
          ),
          BarberProfile(
            id: 'barber_elena',
            name: 'Elena V.',
            rating: 4.8,
            availableSlot: '11:30 AM',
            specialty: 'Editorial Cut',
          ),
        ],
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
      final corpus = <LocationSuggestion>[];
      final seenLabels = <String>{};

      void addSuggestion(LocationSuggestion item) {
        final key = item.displayLabel.trim().toLowerCase();
        if (key.isEmpty || !seenLabels.add(key)) return;
        corpus.add(item);
      }

      final api = _api;
      if (api != null) {
        if (_cachedStudioLocations == null) {
          final studiosResult = await getStudios();
          studiosResult.fold(
            onFailure: (_) {},
            onSuccess: (studios) {
              _cachedStudioLocations = studios
                  .where((s) => s.address.trim().isNotEmpty)
                  .map(
                    (s) => LocationSuggestion(
                      id: 'studio_loc_${s.id}',
                      title: s.address,
                      address: s.name,
                      displayLabel: s.address.split(',').last.trim(),
                    ),
                  )
                  .toList();
            },
          );
        }
        for (final item in _cachedStudioLocations ?? const <LocationSuggestion>[]) {
          addSuggestion(item);
        }
      }

      for (final item in _locationCorpus) {
        addSuggestion(item);
      }

      final normalized = query.trim().toLowerCase();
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
  Future<Result<LocationSuggestion>> getCurrentLocation() async {
    try {
      final api = _api;
      if (api != null) {
        final studiosResult = await getStudios();
        final resolved = studiosResult.fold(
          onFailure: (_) => null,
          onSuccess: (studios) {
            if (studios.isEmpty) return null;
            final first = studios.first;
            final city = first.address.split(',').last.trim();
            final label = city.isNotEmpty ? city : first.address;
            if (label.isEmpty) return null;
            return LocationSuggestion(
              id: 'current_${first.id}',
              title: first.address.isNotEmpty ? first.address : label,
              address: first.name,
              displayLabel: label,
            );
          },
        );
        if (resolved != null) return Success(resolved);
        return Success(_locationCorpus.first);
      }
      return Success(
        _locationCorpus.firstWhere(
          (loc) => loc.id == 'loc_soho',
          orElse: () => _locationCorpus.first,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to detect location: $e'));
    }
  }
}
