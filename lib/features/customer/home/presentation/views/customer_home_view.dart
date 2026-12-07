import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/category_chips_row.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/featured_offer_card.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_search_bar.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_top_bar.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/studio_card.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/studio_filter_sheet.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';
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
              child: CircularProgressIndicator(color: AppColorConstants.espresso),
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
            color: AppColorConstants.espresso,
            onRefresh: () => controller.loadHomeFeed(
              location: feed.currentLocation,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
              children: [
                HomeTopBar(
                  location: feed.currentLocation,
                  onLocationTap: () => _showMessage(
                    context,
                    'Location picker coming soon (${feed.currentLocation})',
                  ),
                  onReferTap: () {
                    if (Get.isRegistered<CustomerShellController>()) {
                      Get.find<CustomerShellController>().changeTab(1);
                    }
                  },
                  onMembershipTap: () =>
                      Get.toNamed(AppRoutes.customerServiceSession),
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
                const SizedBox(height: 14),
                CategoryChipsRow(
                  selectedCategory: controller.filter.value.category,
                  onSelect: controller.selectCategory,
                ),
                const SizedBox(height: 18),
                FeaturedOfferCard(
                  offer: feed.featuredOffer,
                  onCodeTap: () => _copyOfferCode(
                    context,
                    feed.featuredOffer.promoCode,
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
                          fontFamily: 'Georgia',
                          fontFamilyFallback: ['Times New Roman', 'serif'],
                          fontSize: AppFontSizes.titleLarge,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.espresso,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${feed.openStudiosCount} open now',
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.mutedBrown,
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
                      style: TextStyle(color: AppColorConstants.mutedBrown),
                    ),
                  )
                else
                  ...controller.visibleStudios.map(
                    (studio) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: StudioCard(
                        studio: studio,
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

  Future<void> _copyOfferCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      _showMessage(context, 'Promo code $code copied');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
