import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_search_bar.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_top_bar.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/studio_card.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/studio_filter_sheet.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/treatment_showcase_section.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// End-User Home page displaying location, search, categories, featured offer, and nearby studios.
class CustomerHomeView extends GetView<CustomerHomeController> {
  const CustomerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.feed.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final feed = controller.feed.value;
          if (feed == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load nearby studios.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: controller.loadHomeFeed,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: AppColorConstants.primary,
            onRefresh: () => controller.loadHomeFeed(
              location: feed.currentLocation,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
              children: [
                HomeTopBar(
                  location: feed.currentLocation,
                  onLocationTap: () {
                    controller.prepareLocationSearch();
                    Get.toNamed<void>(AppRoutes.customerLocation);
                  },
                  onReferTap: () {
                    if (Get.isRegistered<CustomerShellController>()) {
                      Get.find<CustomerShellController>().changeTab(1);
                    }
                  },
                  onMembershipTap: () =>
                      Get.toNamed(AppRoutes.customerMembership),
                ),
                const SizedBox(height: 14),
                HomeSearchBar(
                  controller: controller.searchController,
                  suggestions: controller.searchSuggestions.toList(),
                  hasActiveFilters: controller.filter.value.hasActiveExtraFilters,
                  onChanged: controller.onSearchChanged,
                  onClear: controller.clearSearch,
                  onSuggestionTap: controller.applySuggestion,
                  onFilterTap: () => _openFilterSheet(context),
                ),
                const SizedBox(height: 18),
                TreatmentShowcaseSection(
                  selectedCategory: controller.selectedTreatmentCategory.value,
                  items: controller.visibleTreatments,
                  favoriteIds: controller.favoriteTreatmentIds.toSet(),
                  onSelectCategory: controller.selectTreatmentCategory,
                  onToggleFavorite: controller.toggleFavoriteTreatment,
                  onBookNow: (item) => Get.toNamed(
                    AppRoutes.customerBooking,
                    arguments: controller.resolveStudioForTreatment(item),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Expanded(
                      child: Text(
                        'Nearby Studios',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.titleLarge,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${feed.openStudiosCount} open now',
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (controller.visibleStudios.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'No studios match your current search or filters.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  )
                else
                  ...controller.visibleStudios.map(
                    (studio) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: StudioCard(
                        studio: studio,
                        activeCategory: controller.filter.value.category,
                        onTap: () => Get.toNamed(
                          AppRoutes.customerSalonDetail,
                          arguments: studio,
                        ),
                        onBookNow: () => Get.toNamed(
                          AppRoutes.customerBooking,
                          arguments: studio,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _openFilterSheet(BuildContext context) {
    final active = controller.filter.value;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StudioFilterSheet(
        initialMinRating: active.minRating,
        initialOnlyOpenNow: active.onlyOpenNow,
        onApply: (minRating, onlyOpenNow) => controller.updateExtraFilters(
          minRating: minRating,
          onlyOpenNow: onlyOpenNow,
        ),
        onReset: controller.resetExtraFilters,
      ),
    );
  }
}
