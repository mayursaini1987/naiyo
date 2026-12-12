import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_banner_image.dart';

/// Featured offer card displaying the privilege banner image, editorial title, and promo code.
class FeaturedOfferCard extends StatelessWidget {
  const FeaturedOfferCard({
    super.key,
    required this.offer,
    required this.onCodeTap,
    this.selectedCategory = StudioCategory.all,
    this.variationIndex = 0,
  });

  final PromoOffer offer;
  final VoidCallback onCodeTap;
  final StudioCategory selectedCategory;
  final int variationIndex;

  @override
  Widget build(BuildContext context) {
    final bannerImage = offer.resolveImage(
      category: selectedCategory,
      variationIndex: variationIndex,
    );
    final badgeLabel = selectedCategory == StudioCategory.all
        ? 'Featured Ritual'
        : selectedCategory.label;

    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              HomeBannerImage(
                imagePath: bannerImage,
                height: 132,
                fallbackIcon: Icons.spa_outlined,
                fallbackLabel: offer.eyebrow,
              ),
              Positioned(
                top: 12,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.textPrimary.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: AppColorConstants.secondaryContainer,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        badgeLabel,
                        style: const TextStyle(
                          fontSize: AppFontSizes.caption,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.eyebrow,
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        offer.title,
                        style: const TextStyle(
                          fontSize: AppFontSizes.heading,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: onCodeTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          offer.promoCode,
                          style: const TextStyle(
                            fontSize: AppFontSizes.caption,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColorConstants.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  offer.subtitle,
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    height: 1.35,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
