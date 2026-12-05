import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/features/customer/home/domain/entities/home_feed.dart';
import 'package:naiyo/features/customer/home/domain/entities/salon_studio.dart';
import 'package:naiyo/features/customer/home/domain/entities/studio_category.dart';
import 'package:naiyo/features/customer/home/domain/entities/studio_filter.dart';
import 'package:naiyo/features/customer/home/domain/usecases/get_home_feed_usecase.dart';
import 'package:naiyo/features/customer/home/domain/usecases/get_search_suggestions_usecase.dart';

/// MVVM ViewModel for Customer Home discovery, search, and category filtering.
class CustomerHomeViewModel extends GetxController {
  CustomerHomeViewModel({
    required this._getHomeFeedUseCase,
    required this._getSearchSuggestionsUseCase,
  });

  final GetHomeFeedUseCase _getHomeFeedUseCase;
  final GetSearchSuggestionsUseCase _getSearchSuggestionsUseCase;

  final searchController = TextEditingController();

  final Rxn<HomeFeed> feed = Rxn<HomeFeed>();
  final RxList<SalonStudio> visibleStudios = <SalonStudio>[].obs;
  final RxList<String> searchSuggestions = <String>[].obs;
  final Rx<StudioFilter> filter = const StudioFilter().obs;

  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadHomeFeed();
  }

  Future<void> loadHomeFeed({String? location}) async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _getHomeFeedUseCase(
      GetHomeFeedParams(location: location),
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loadedFeed) {
        feed.value = loadedFeed;
        _applyFilters();
      },
    );
  }

  void selectCategory(StudioCategory category) {
    filter.value = filter.value.copyWith(category: category);
    _applyFilters();
  }

  Future<void> onSearchChanged(String query) async {
    filter.value = filter.value.copyWith(query: query);
    _applyFilters();

    if (query.trim().isEmpty) {
      searchSuggestions.clear();
      return;
    }

    final result = await _getSearchSuggestionsUseCase(query);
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
    super.onClose();
  }
}
