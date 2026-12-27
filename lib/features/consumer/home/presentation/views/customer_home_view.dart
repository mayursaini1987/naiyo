import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_search_bar.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_top_bar.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/offer_showcase_section.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/studio_card.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/studio_filter_sheet.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// End-User Home page displaying location, search, categories, featured offer, and nearby studios.
class CustomerHomeView extends GetView<CustomerHomeController> {
  const CustomerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.feed.value == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
            );
          }

          final feed = controller.feed.value;
          if (feed == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load nearby studios.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    Wrap(
                      spacing: 12.w,
                      runSpacing: 8.h,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: controller.loadHomeFeed,
                          child: const Text('Retry'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            controller.prepareLocationSearch();
                            Get.toNamed<void>(AppRoutes.customerLocation);
                          },
                          child: const Text('Choose Location'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: AppColorConstants.primary,
            onRefresh: () =>
                controller.loadHomeFeed(location: feed.currentLocation),
            child: ListView(
              padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 24.h),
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
                SizedBox(height: 14.h),
                HomeSearchBar(
                  controller: controller.searchController,
                  suggestions: controller.searchSuggestions.toList(),
                  hasActiveFilters:
                      controller.filter.value.hasActiveExtraFilters,
                  onChanged: controller.onSearchChanged,
                  onClear: controller.clearSearch,
                  onSuggestionTap: controller.applySuggestion,
                  onFilterTap: () => _openFilterSheet(context),
                ),
                if (controller.errorMessage.value != null) ...[
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            controller.errorMessage.value!,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => controller.loadHomeFeed(
                            location: feed.currentLocation,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ],
                if (feed.offers.isNotEmpty) ...[
                  SizedBox(height: 20.h),
                  Text(
                    'Offers for you',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  OfferShowcaseSection(
                    offers: controller.visibleOffers,
                    availableAudiences: controller.availableOfferAudiences,
                    selectedAudience: controller.selectedOfferAudience.value,
                    favoriteIds: controller.favoriteOfferIds.toSet(),
                    onSelectAudience: controller.selectOfferAudience,
                    onToggleFavorite: controller.toggleFavoriteOffer,
                    onBookNow: (offer) => Get.toNamed(
                      AppRoutes.customerBooking,
                      arguments: controller.resolveStudioForOffer(offer),
                    ),
                  ),
                ],
                SizedBox(height: 22.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'Nearby Studios',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      '${feed.openStudiosCount} open now',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                if (controller.visibleStudios.isEmpty)
                  Container(
                    padding: EdgeInsets.all(24.r),
                    decoration: BoxDecoration(
                      color: AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: AppColorConstants.border),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColorConstants.shadowLight,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'No studios match your current search or filters.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  )
                else
                  ...controller.visibleStudios.map(
                    (studio) => Padding(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: StudioCard(
                        key: ValueKey(studio.id),
                        studio: studio,
                        basePriceService: controller.basePriceServiceFor(
                          studio,
                        ),
                        activeCategory: controller.filter.value.category,
                        onTap: () => Get.toNamed(
                          AppRoutes.customerSalonDetail,
                          arguments: studio,
                        ),
                        onBookNow: () => Get.toNamed(
                          AppRoutes.customerSalonDetail,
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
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
