import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed.dart';
import 'package:naiyo/features/consumer/home/data/models/haircut_price.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_details.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_filter.dart';
import 'package:naiyo/features/consumer/home/data/models/treatment_showcase.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository.dart';

/// GetX Controller for Consumer Home discovery, location selection, search, and category filtering.
class CustomerHomeController extends GetxController {
  CustomerHomeController({required this._repository});

  final CustomerHomeRepository _repository;

  final searchController = TextEditingController();
  final locationSearchController = TextEditingController();

  final Rxn<HomeFeed> feed = Rxn<HomeFeed>();
  final RxList<SalonStudio> visibleStudios = <SalonStudio>[].obs;
  final RxList<String> searchSuggestions = <String>[].obs;
  final Rx<StudioFilter> filter = const StudioFilter().obs;

  final RxList<LocationSuggestion> locationResults = <LocationSuggestion>[].obs;
  final RxString locationQuery = ''.obs;
  final RxBool isSearchingLocations = false.obs;
  final RxBool isResolvingLocation = false.obs;
  final RxBool isDetectingLocation = false.obs;
  final RxnString locationErrorMessage = RxnString();
  final RxnString selectedLocation = RxnString();

  Timer? _locationSearchDebounce;
  int _locationSearchSeq = 0;
  int _loadFeedSeq = 0;

  final RxBool isLoading = false.obs;
  final RxnString userGender = RxnString();
  final RxnString errorMessage = RxnString();
  final RxMap<String, StudioDetails> studioDetailsCache =
      <String, StudioDetails>{}.obs;
  final RxBool isLoadingStudioDetails = false.obs;
  final RxnString studioDetailsError = RxnString();
  final RxInt heroVariationIndex = 0.obs;
  final RxSet<String> favoriteStudioIds = <String>{}.obs;
  final Rx<TreatmentCategory> selectedTreatmentCategory =
      TreatmentCategory.popular.obs;
  final RxSet<String> favoriteTreatmentIds = <String>{}.obs;
  bool _hasLoadedOnce = false;

  static const List<TreatmentShowcaseItem> _treatmentCatalog = [
    TreatmentShowcaseItem(
      id: 'treatment_acne',
      title: 'Acne\nTreatment',
      subtitle: 'Clear, calm &\nhealthy skin',
      imagePath: 'assets/images/home/treatment_acne.jpg',
      category: TreatmentCategory.skinCare,
      backdropColor: Color(0xFF3154B5),
      studioCategory: StudioCategory.hotTowel,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_botanical_facial',
      title: 'Botanical\nGlow Facial',
      subtitle: 'Deep hydration &\nradiant finish',
      imagePath: 'assets/images/home/studio_atelier_lumiere.jpg',
      category: TreatmentCategory.skinCare,
      backdropColor: Color(0xFF234EE0),
      studioCategory: StudioCategory.hotTowel,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_precision_fade',
      title: 'Precision\nHair & Fade',
      subtitle: 'Tailored cuts &\nscalp care',
      imagePath: 'assets/images/home/service_haircut_fade.jpg',
      category: TreatmentCategory.hairCare,
      backdropColor: Color(0xFF142454),
      studioCategory: StudioCategory.haircutAndFade,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_hot_towel',
      title: 'Hot Towel\nSpa Ritual',
      subtitle: 'Steam therapy &\nsoothing finish',
      imagePath: 'assets/images/home/offer_hot_towel.jpg',
      category: TreatmentCategory.treatments,
      backdropColor: Color(0xFF1D43C2),
      studioCategory: StudioCategory.hotTowel,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_beard_sculpt',
      title: 'Signature\nBeard Care',
      subtitle: 'Sharp lines &\nconditioning oil',
      imagePath: 'assets/images/home/service_beard_ritual.jpg',
      category: TreatmentCategory.hairCare,
      backdropColor: Color(0xFF193279),
      studioCategory: StudioCategory.beardRitual,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_scalp_detox',
      title: 'Scalp Detox\nTherapy',
      subtitle: 'Purifying mist &\nmassage ritual',
      imagePath: 'assets/images/home/studio_maison_noir.jpg',
      category: TreatmentCategory.treatments,
      backdropColor: Color(0xFF2D54CC),
      studioCategory: StudioCategory.all,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    updateUserGender(
      Get.isRegistered<StorageService>()
          ? Get.find<StorageService>().readString(AppConstants.keyUserGender)
          : null,
    );
    final initialLocation = _resolveInitialLocation();
    if (initialLocation != null) {
      selectedLocation.value = initialLocation;
    }
    loadHomeFeed();
    onLocationSearchChanged('');
  }

  String? _resolveInitialLocation() {
    final args = Get.arguments;
    if (args is Map) {
      final rawLat = args['latitude'];
      final rawLng = args['longitude'];
      final argLat = rawLat is num ? rawLat.toDouble() : null;
      final argLng = rawLng is num ? rawLng.toDouble() : null;
      if (CurrentLocationService.areValidCoordinates(argLat, argLng) &&
          Get.isRegistered<CurrentLocationService>()) {
        Get.find<CurrentLocationService>().rememberCoordinates(
          LocationCoordinates(latitude: argLat!, longitude: argLng!),
        );
      }
      if (args['location'] is String) {
        final argLocation = (args['location'] as String).trim();
        if (argLocation.isNotEmpty) {
          if (Get.isRegistered<CurrentLocationService>()) {
            Get.find<CurrentLocationService>().rememberLocation(argLocation);
          }
          return argLocation;
        }
      }
    }
    if (Get.isRegistered<CurrentLocationService>()) {
      final inMemory =
          Get.find<CurrentLocationService>().rememberedLocation?.trim();
      if (inMemory != null && inMemory.isNotEmpty) return inMemory;
    }
    if (Get.isRegistered<StorageService>()) {
      final stored = Get.find<StorageService>()
          .readString(AppConstants.keyUserLocation)
          ?.trim();
      if (stored != null && stored.isNotEmpty) {
        if (Get.isRegistered<CurrentLocationService>()) {
          Get.find<CurrentLocationService>().rememberLocation(stored);
        }
        return stored;
      }
    }
    return null;
  }

  Future<void> loadHomeFeed({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    final seq = ++_loadFeedSeq;
    isLoading.value = true;
    errorMessage.value = null;

    final resolvedLocation = (location ?? selectedLocation.value)?.trim();
    final coordinates = await _ensureCoordinatesForSearch(
      explicitLatitude: latitude,
      explicitLongitude: longitude,
      locationLabel: resolvedLocation,
    );
    if (seq != _loadFeedSeq || isClosed) return;

    final targetLocation = (resolvedLocation != null && resolvedLocation.isNotEmpty)
        ? resolvedLocation
        : selectedLocation.value;

    final result = await _repository.getHomeFeed(
      location: targetLocation,
      radiusKm: radiusKm,
      latitude: coordinates?.latitude,
      longitude: coordinates?.longitude,
    );
    if (seq != _loadFeedSeq || isClosed) return;

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loadedFeed) {
        if (_hasLoadedOnce) {
          heroVariationIndex.value++;
        } else {
          _hasLoadedOnce = true;
        }
        studioDetailsCache.clear();
        feed.value = loadedFeed;
        _applyFilters();
        unawaited(_loadCardPrices(loadedFeed.studios, seq));
      },
    );
  }

  void updateUserGender(String? gender) {
    userGender.value = ProfileValidators.normalizeGender(gender);
  }

  double? haircutPriceFor(SalonStudio studio) {
    final prices = studio.haircutPrices.isNotEmpty
        ? studio.haircutPrices
        : studioDetailsCache[studio.id]?.studio.haircutPrices ?? const [];
    return HaircutPrice.forGender(prices, userGender.value);
  }

  Future<void> _loadCardPrices(List<SalonStudio> studios, int seq) async {
    final pending = studios.where((studio) =>
        studio.id.isNotEmpty && studio.haircutPrices.isEmpty &&
        !studioDetailsCache.containsKey(studio.id)).toList();
    // Limit concurrent detail requests when search results omit services.
    for (var i = 0; i < pending.length; i += 4) {
      if (isClosed || seq != _loadFeedSeq) return;
      await Future.wait(pending.skip(i).take(4).map((studio) async {
        try {
          final result = await _repository.getStudioDetails(studio.id);
          if (isClosed || seq != _loadFeedSeq) return;
          result.fold(
            onFailure: (_) {},
            onSuccess: (details) => studioDetailsCache[studio.id] = details,
          );
        } catch (_) {
          // A failed price lookup should not prevent other cards from loading.
        }
      }));
    }
  }

  Future<LocationCoordinates?> _ensureCoordinatesForSearch({
    double? explicitLatitude,
    double? explicitLongitude,
    String? locationLabel,
  }) async {
    final locationService = Get.isRegistered<CurrentLocationService>()
        ? Get.find<CurrentLocationService>()
        : null;

    if (CurrentLocationService.areValidCoordinates(
      explicitLatitude,
      explicitLongitude,
    )) {
      final explicitCoords = LocationCoordinates(
        latitude: explicitLatitude!,
        longitude: explicitLongitude!,
      );
      await locationService?.rememberCoordinates(explicitCoords);
      return explicitCoords;
    }

    if (locationService == null) {
      return null;
    }

    final trimmedLabel = locationLabel?.trim();
    final rememberedLabel = locationService.rememberedLocation?.trim();
    final isGenericCurrentLocation =
        trimmedLabel != null &&
        trimmedLabel.toLowerCase() == 'current location';
    final labelMatchesRemembered =
        trimmedLabel == null ||
        trimmedLabel.isEmpty ||
        isGenericCurrentLocation ||
        rememberedLabel == null ||
        rememberedLabel.isEmpty ||
        trimmedLabel.toLowerCase() == rememberedLabel.toLowerCase();

    final saved = locationService.rememberedCoordinates;
    if (saved != null && labelMatchesRemembered) {
      return saved;
    }

    if (!labelMatchesRemembered &&
        trimmedLabel.isNotEmpty &&
        !isGenericCurrentLocation) {
      final geocoded = await locationService.resolveCoordinatesForAddress(
        trimmedLabel,
      );
      if (geocoded != null) {
        return geocoded;
      }
      return null;
    }

    // Try live GPS coordinates first when location permission is granted (or can
    // be requested on initial home load in live API mode). Skip platform-channel
    // GPS lookup in offline widget tests unless skipPlatformChannel is enabled.
    final hasApi = Get.isRegistered<ApiClient>();
    if (!hasApi && !locationService.skipPlatformChannel) {
      if (locationLabel != null && locationLabel.isNotEmpty) {
        return locationService.resolveCoordinatesForAddress(locationLabel);
      }
      return null;
    }

    var canUseGps = !Get.isRegistered<PermissionService>();
    if (Get.isRegistered<PermissionService>()) {
      final permissions = Get.find<PermissionService>();
      var status = await permissions.checkLocationPermission();
      if (status != AppPermissionStatus.granted &&
          hasApi &&
          (locationLabel == null || locationLabel.isEmpty)) {
        status = await permissions.requestLocationPermission();
      }
      canUseGps = status == AppPermissionStatus.granted;
    }

    if (canUseGps) {
      try {
        final gpsCoordinates = await locationService.getCurrentCoordinates();
        if (selectedLocation.value == null ||
            selectedLocation.value!.trim().isEmpty) {
          final options = await locationService.getCurrentLocationOptions();
          final city = options.firstWhere(
            (option) => option.category == 'City',
            orElse: () => options.last,
          );
          selectedLocation.value = city.value;
          await locationService.rememberLocation(city.value);
        }
        return gpsCoordinates;
      } catch (_) {
        // Fall through to forward-geocoding locationLabel if available.
      }
    }

    if (locationLabel != null && locationLabel.isNotEmpty) {
      return locationService.resolveCoordinatesForAddress(locationLabel);
    }
    return null;
  }

  void prepareLocationSearch() {
    _locationSearchDebounce?.cancel();
    isSearchingLocations.value = false;
    isResolvingLocation.value = false;
    locationErrorMessage.value = null;
    locationSearchController.clear();
    onLocationSearchChanged('');
  }

  Future<void> onLocationSearchChanged(String query) async {
    locationQuery.value = query;
    locationErrorMessage.value = null;
    _locationSearchDebounce?.cancel();

    final trimmed = query.trim();
    final seq = ++_locationSearchSeq;
    final usePlacesDebounce =
        Get.isRegistered<GooglePlacesService>() && trimmed.length >= 2;

    if (!usePlacesDebounce) {
      isSearchingLocations.value = false;
      await _executeLocationSearch(query, seq: seq);
      return;
    }

    isSearchingLocations.value = true;
    _locationSearchDebounce = Timer(
      const Duration(milliseconds: 300),
      () => _executeLocationSearch(query, seq: seq),
    );
  }

  Future<void> _executeLocationSearch(
    String query, {
    required int seq,
  }) async {
    final result = await _repository.searchLocations(query);
    if (seq != _locationSearchSeq || isClosed) return;
    isSearchingLocations.value = false;
    result.fold(
      onFailure: (failure) {
        locationResults.clear();
        locationErrorMessage.value = failure.message;
      },
      onSuccess: locationResults.assignAll,
    );
  }

  void clearLocationSearch() {
    locationSearchController.clear();
    onLocationSearchChanged('');
  }

  Future<void> selectLocation(
    LocationSuggestion suggestion, {
    bool preserveGpsCoordinates = false,
  }) async {
    if (isResolvingLocation.value) return;
    locationErrorMessage.value = null;
    isResolvingLocation.value = true;

    try {
      LocationCoordinates? nextCoordinates;
      final locationService = Get.isRegistered<CurrentLocationService>()
          ? Get.find<CurrentLocationService>()
          : null;

      if (CurrentLocationService.areValidCoordinates(
        suggestion.latitude,
        suggestion.longitude,
      )) {
        nextCoordinates = LocationCoordinates(
          latitude: suggestion.latitude!,
          longitude: suggestion.longitude!,
        );
        await locationService?.rememberCoordinates(nextCoordinates);
      } else if (preserveGpsCoordinates &&
          locationService?.rememberedCoordinates != null) {
        nextCoordinates = locationService!.rememberedCoordinates;
      } else {
        final resolved = await _repository.resolveLocationCoordinates(suggestion);
        String? resolveFailure;
        resolved.fold(
          onFailure: (failure) => resolveFailure = failure.message,
          onSuccess: (coords) => nextCoordinates = coords,
        );

        if (nextCoordinates != null) {
          await locationService?.rememberCoordinates(nextCoordinates!);
        } else {
          if (Get.isRegistered<ApiClient>() || suggestion.isGooglePlace) {
            locationErrorMessage.value =
                resolveFailure ??
                'Could not determine coordinates for "${suggestion.displayLabel}". Choose another location or use GPS.';
            return;
          }
          await locationService?.clearRememberedCoordinates();
        }
      }

      await locationService?.rememberLocation(suggestion.displayLabel);
      selectedLocation.value = suggestion.displayLabel;
      if (Get.isRegistered<StorageService>()) {
        await Get.find<StorageService>().writeString(
          AppConstants.keyUserLocation,
          suggestion.displayLabel,
        );
      }
      if (searchController.text.isNotEmpty || filter.value.query.isNotEmpty) {
        searchController.clear();
        searchSuggestions.clear();
        filter.value = filter.value.copyWith(query: '');
      }
      await loadHomeFeed(
        location: suggestion.displayLabel,
        latitude: nextCoordinates?.latitude,
        longitude: nextCoordinates?.longitude,
      );
      Get.back<void>();
    } finally {
      isResolvingLocation.value = false;
    }
  }

  /// Resolves coordinates for a user-typed location string and reloads Home using lat/lng.
  Future<void> submitTypedLocation(String rawQuery) async {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return;

    locationErrorMessage.value = null;
    if (Get.isRegistered<GooglePlacesService>() &&
        trimmed.length >= 2 &&
        isSearchingLocations.value) {
      _locationSearchDebounce?.cancel();
      await _executeLocationSearch(trimmed, seq: ++_locationSearchSeq);
    }

    final exactMatch = locationResults.firstWhereOrNull(
      (item) =>
          item.displayLabel.toLowerCase() == trimmed.toLowerCase() ||
          item.title.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exactMatch != null) {
      await selectLocation(exactMatch);
      return;
    }

    if (locationResults.isNotEmpty && locationResults.first.isGooglePlace) {
      await selectLocation(locationResults.first);
      return;
    }

    LocationCoordinates? coords;
    if (Get.isRegistered<CurrentLocationService>()) {
      coords = await Get.find<CurrentLocationService>()
          .resolveCoordinatesForAddress(trimmed);
    }
    if (coords == null && Get.isRegistered<ApiClient>()) {
      locationErrorMessage.value =
          'Could not find coordinates for "$trimmed". Try another location or use your current location.';
      return;
    }

    await selectLocation(
      LocationSuggestion(
        id: 'typed_${trimmed.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
        title: trimmed,
        address: trimmed,
        displayLabel: trimmed,
        latitude: coords?.latitude,
        longitude: coords?.longitude,
      ),
    );
  }

  Future<void> loadStudioDetails(String studioId) async {
    if (studioId.trim().isEmpty) return;
    if (studioDetailsCache.containsKey(studioId)) return;
    isLoadingStudioDetails.value = true;
    studioDetailsError.value = null;

    final result = await _repository.getStudioDetails(studioId);
    isLoadingStudioDetails.value = false;

    result.fold(
      onFailure: (failure) => studioDetailsError.value = failure.message,
      onSuccess: (details) => studioDetailsCache[studioId] = details,
    );
  }

  Future<void> useCurrentLocation() async {
    isDetectingLocation.value = true;
    locationErrorMessage.value = null;

    try {
      if (Get.isRegistered<PermissionService>()) {
        final permissions = Get.find<PermissionService>();
        var status = await permissions.checkLocationPermission();
        if (status != AppPermissionStatus.granted) {
          status = await permissions.requestLocationPermission();
        }
        if (status != AppPermissionStatus.granted) {
          locationErrorMessage.value =
              'Location permission is required to use your current location.';
          return;
        }
      }

      final locationService = Get.find<CurrentLocationService>();
      final coordinates = await locationService.getCurrentCoordinates(
        forceRefresh: true,
      );
      final options = await locationService.getCurrentLocationOptions();
      final city = options.firstWhere(
        (option) => option.category == 'City',
        orElse: () => options.last,
      );
      await selectLocation(
        LocationSuggestion(
          id: 'current_gps',
          title: city.value,
          address: city.value,
          displayLabel: city.value,
          latitude: coordinates.latitude,
          longitude: coordinates.longitude,
        ),
        preserveGpsCoordinates: true,
      );
    } on LocationServicesDisabledException {
      locationErrorMessage.value =
          'Turn on Location Services on your device and try again.';
    } catch (_) {
      locationErrorMessage.value =
          'Could not detect your location. Check location settings and try again.';
    } finally {
      isDetectingLocation.value = false;
    }
  }

  void selectCategory(StudioCategory category) {
    filter.value = filter.value.copyWith(category: category);
    _applyFilters();
  }

  bool isStudioFavorite(String studioId) =>
      favoriteStudioIds.contains(studioId);

  void toggleFavoriteStudio(String studioId) {
    if (favoriteStudioIds.contains(studioId)) {
      favoriteStudioIds.remove(studioId);
    } else {
      favoriteStudioIds.add(studioId);
    }
  }

  List<TreatmentShowcaseItem> get visibleTreatments {
    final active = selectedTreatmentCategory.value;
    if (active == TreatmentCategory.popular) {
      return _treatmentCatalog.take(4).toList();
    }
    return _treatmentCatalog
        .where((item) => item.category == active)
        .toList();
  }

  void selectTreatmentCategory(TreatmentCategory category) {
    selectedTreatmentCategory.value = category;
  }

  void toggleFavoriteTreatment(String treatmentId) {
    if (favoriteTreatmentIds.contains(treatmentId)) {
      favoriteTreatmentIds.remove(treatmentId);
    } else {
      favoriteTreatmentIds.add(treatmentId);
    }
  }

  SalonStudio? resolveStudioForTreatment(TreatmentShowcaseItem item) {
    final studios = feed.value?.studios ?? const <SalonStudio>[];
    if (studios.isEmpty) return null;
    if (item.studioCategory != StudioCategory.all) {
      for (final studio in studios) {
        if (studio.categories.contains(item.studioCategory)) {
          return studio;
        }
      }
    }
    return studios.first;
  }

  Future<void> onSearchChanged(String query) async {
    filter.value = filter.value.copyWith(query: query);
    _applyFilters();

    if (query.trim().isEmpty) {
      searchSuggestions.clear();
      return;
    }

    final result = await _repository.getSearchSuggestions(query);
    result.fold(
      onFailure: (_) => searchSuggestions.clear(),
      onSuccess: searchSuggestions.assignAll,
    );
  }

  void applySuggestion(String suggestion) {
    searchController.text = suggestion;
    searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    filter.value = filter.value.copyWith(query: suggestion);
    searchSuggestions.clear();
    _applyFilters();
  }

  void clearSearch() {
    searchController.clear();
    searchSuggestions.clear();
    filter.value = filter.value.copyWith(query: '');
    _applyFilters();
  }

  void updateExtraFilters({
    required double minRating,
    required bool onlyOpenNow,
  }) {
    filter.value = filter.value.copyWith(
      minRating: minRating,
      onlyOpenNow: onlyOpenNow,
    );
    _applyFilters();
  }

  void resetExtraFilters() {
    filter.value = filter.value.copyWith(
      minRating: 0.0,
      onlyOpenNow: false,
    );
    _applyFilters();
  }

  void _applyFilters() {
    final allStudios = feed.value?.studios ?? const <SalonStudio>[];
    final active = filter.value;
    final query = active.query.trim().toLowerCase();

    final filtered = allStudios.where((studio) {
      final matchesCategory = active.category == StudioCategory.all ||
          studio.categories.contains(active.category);
      final matchesQuery = query.isEmpty ||
          studio.name.toLowerCase().contains(query) ||
          studio.categories.any(
            (c) => c.label.toLowerCase().contains(query),
          );
      final matchesRating = studio.rating >= active.minRating;
      final matchesOpen = !active.onlyOpenNow || studio.isOpenNow;

      return matchesCategory && matchesQuery && matchesRating && matchesOpen;
    }).toList();

    visibleStudios.assignAll(filtered);
  }

  @override
  void onClose() {
    _locationSearchDebounce?.cancel();
    searchController.dispose();
    locationSearchController.dispose();
    super.onClose();
  }
}
