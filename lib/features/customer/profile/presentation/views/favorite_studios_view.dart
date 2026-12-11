import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/studio_card.dart';

/// Displays the customer's favorited studios and treatments with quick booking links.
class FavoriteStudiosView extends StatelessWidget {
  const FavoriteStudiosView({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.isRegistered<CustomerHomeController>()
        ? Get.find<CustomerHomeController>()
        : null;

    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Saved Studios'),
      ),
      body: SafeArea(
        child: homeController == null
            ? const Center(child: Text('No saved studios yet.'))
            : Obx(() {
                final studios = homeController.feed.value?.studios ?? const [];
                final favoriteStudios = studios
                    .where((s) => homeController.favoriteStudioIds.contains(s.id))
                    .toList();
                final favoriteTreatments = homeController.favoriteTreatmentIds;

                if (favoriteStudios.isEmpty && favoriteTreatments.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppColorConstants.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite_border_rounded,
                              size: 30,
                              color: AppColorConstants.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'No saved studios yet',
                            style: TextStyle(
                              fontSize: AppFontSizes.title,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap the heart icon on any salon or treatment to save it here for quick booking.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppFontSizes.body,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  children: [
                    if (favoriteStudios.isNotEmpty) ...[
                      Text(
                        'Saved Salons (${favoriteStudios.length})',
                        style: const TextStyle(
                          fontSize: AppFontSizes.titleLarge,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...favoriteStudios.map(
                        (studio) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: StudioCard(
                            studio: studio,
                            activeCategory: homeController.filter.value.category,
                            onTap: () => Get.toNamed<void>(
                              AppRoutes.customerSalonDetail,
                              arguments: studio,
                            ),
                            onBookNow: () => Get.toNamed<void>(
                              AppRoutes.customerBooking,
                              arguments: studio,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (favoriteTreatments.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Saved Treatments (${favoriteTreatments.length})',
                        style: const TextStyle(
                          fontSize: AppFontSizes.titleLarge,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...favoriteTreatments.map(
                        (id) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColorConstants.cardSurface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColorConstants.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                color: AppColorConstants.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  id.replaceFirst('treatment_', '').replaceAll('_', ' ').toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: AppFontSizes.body,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.textPrimary,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    homeController.toggleFavoriteTreatment(id),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              }),
      ),
    );
  }
}
