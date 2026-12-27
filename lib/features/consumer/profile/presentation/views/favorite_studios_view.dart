import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/studio_card.dart';

/// Displays the consumer's favorited studios and treatments with quick booking links.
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
                    .where(
                      (s) => homeController.favoriteStudioIds.contains(s.id),
                    )
                    .toList();
                final favoriteOffers = homeController.homeOffers
                    .where(
                      (offer) =>
                          homeController.favoriteOfferIds.contains(offer.id),
                    )
                    .toList();

                if (favoriteStudios.isEmpty && favoriteOffers.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.r),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64.r,
                            height: 64.r,
                            decoration: const BoxDecoration(
                              color: AppColorConstants.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.favorite_border_rounded,
                              size: 30.r,
                              color: AppColorConstants.primary,
                            ),
                          ),
                          SizedBox(height: 14.h),
                          Text(
                            'No saved studios yet',
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'Tap the heart icon on any salon or offer to save it here for quick booking.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
                  children: [
                    if (favoriteStudios.isNotEmpty) ...[
                      Text(
                        'Saved Salons (${favoriteStudios.length})',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      ...favoriteStudios.map(
                        (studio) => Padding(
                          padding: EdgeInsets.only(bottom: 14.h),
                          child: StudioCard(
                            studio: studio,
                            activeCategory:
                                homeController.filter.value.category,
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
                    if (favoriteOffers.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        'Saved Offers (${favoriteOffers.length})',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      ...favoriteOffers.map(
                        (offer) => Container(
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            color: AppColorConstants.cardSurface,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: AppColorConstants.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                color: AppColorConstants.primary,
                                size: 20.r,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  offer.title,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.body.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.textPrimary,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => homeController
                                    .toggleFavoriteOffer(offer.id),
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
