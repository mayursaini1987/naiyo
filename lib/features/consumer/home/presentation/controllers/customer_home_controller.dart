import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed.dart';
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
  final RxBool isDetectingLocation = false.obs;
  final RxnString locationErrorMessage = RxnString();
  final RxnString selectedLocation = RxnString();

  final RxBool isLoading = false.obs;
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
      backdropColor: Color(0xFFB59A84),
      studioCategory: StudioCategory.hotTowel,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_botanical_facial',
      title: 'Botanical\nGlow Facial',
      subtitle: 'Deep hydration &\nradiant finish',
      imagePath: 'assets/images/home/studio_atelier_lumiere.jpg',
      category: TreatmentCategory.skinCare,
      backdropColor: Color(0xFF7D6B5D),
      studioCategory: StudioCategory.hotTowel,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_precision_fade',
      title: 'Precision\nHair & Fade',
      subtitle: 'Tailored cuts &\nscalp care',
      imagePath: 'assets/images/home/service_haircut_fade.jpg',
      category: TreatmentCategory.hairCare,
      backdropColor: Color(0xFF332018),
      studioCategory: StudioCategory.haircutAndFade,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_hot_towel',
      title: 'Hot Towel\nSpa Ritual',
      subtitle: 'Steam therapy &\nsoothing finish',
      imagePath: 'assets/images/home/offer_hot_towel.jpg',
      category: TreatmentCategory.treatments,
      backdropColor: Color(0xFF5A453A),
      studioCategory: StudioCategory.hotTowel,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_beard_sculpt',
      title: 'Signature\nBeard Care',
      subtitle: 'Sharp lines &\nconditioning oil',
      imagePath: 'assets/images/home/service_beard_ritual.jpg',
      category: TreatmentCategory.hairCare,
      backdropColor: Color(0xFF423128),
      studioCategory: StudioCategory.beardRitual,
    ),
    TreatmentShowcaseItem(
      id: 'treatment_scalp_detox',
      title: 'Scalp Detox\nTherapy',
      subtitle: 'Purifying mist &\nmassage ritual',
      imagePath: 'assets/images/home/studio_maison_noir.jpg',
      category: TreatmentCategory.treatments,
      backdropColor: Color(0xFF4B382F),
      studioCategory: StudioCategory.all,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    final initialLocation = _resolveInitialLocation();
    if (initialLocation != null) {
      selectedLocation.value = initialLocation;
    }
    loadHomeFeed();
    onLocationSearchChanged('');
  }

  String? _resolveInitialLocation() {
    final args = Get.arguments;
    if (args is Map && args['location'] is String) {
      final argLocation = (args['location'] as String).trim();
      if (argLocation.isNotEmpty) {
        if (Get.isRegistered<CurrentLocationService>()) {
          Get.find<CurrentLocationService>().rememberLocation(argLocation);
        }
        return argLocation;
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

  Future<void> loadHomeFeed({String? location, double? radiusKm}) async {
    isLoading.value = true;
    errorMessage.value = null;

    final targetLocation = location ?? selectedLocation.value;
    final result = await _repository.getHomeFeed(
      location: targetLocation,
      radiusKm: radiusKm,
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loadedFeed) {
        if (_hasLoadedOnce) {
          heroVariationIndex.value++;
        } else {
          _hasLoadedOnce = true;
        }
        feed.value = loadedFeed;
        _applyFilters();
      },
    );
  }

  void prepareLocationSearch() {
    locationErrorMessage.value = null;
    locationSearchController.clear();
    onLocationSearchChanged('');
  }

  Future<void> onLocationSearchChanged(String query) async {
    locationQuery.value = query;
    locationErrorMessage.value = null;

    final result = await _repository.searchLocations(query);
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
    selectedLocation.value = suggestion.displayLabel;
    if (Get.isRegistered<CurrentLocationService>()) {
      final locationService = Get.find<CurrentLocationService>();
      if (!preserveGpsCoordinates) {
        await locationService.clearRememberedCoordinates();
      }
      await locationService.rememberLocation(suggestion.displayLabel);
    }
    if (Get.isRegistered<StorageService>()) {
      await Get.find<StorageService>().writeString(
        AppConstants.keyUserLocation,
        suggestion.displayLabel,
      );
    }
    await loadHomeFeed(location: suggestion.displayLabel);
    Get.back<void>();
  }

  Future<void> loadStudioDetails(String studioId) async {
    if (studioId.trim().isEmpty) return;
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
      final options = await locationService.getCurrentLocationOptions(
        forceRefresh: true,
      );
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
    searchController.dispose();
    locationSearchController.dispose();
    super.onClose();
  }
}
