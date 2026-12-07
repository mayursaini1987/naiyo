import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/home/data/models/promo_offer.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Featured offer card displaying the privilege badge, editorial title, and promo code.
class FeaturedOfferCard extends StatelessWidget {
  const FeaturedOfferCard({
    super.key,
    required this.offer,
    required this.onCodeTap,
  });

  final PromoOffer offer;
  final VoidCallback onCodeTap;

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 112),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.eyebrow,
                  style: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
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
                          fontFamily: 'Georgia',
                          fontFamilyFallback: ['Times New Roman', 'serif'],
                          fontSize: AppFontSizes.heading,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.espresso,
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
                          color: AppColorConstants.creamBadge,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          offer.promoCode,
                          style: const TextStyle(
                            fontSize: AppFontSizes.caption,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColorConstants.espresso,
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
                    fontSize: AppFontSizes.label,
                    height: 1.35,
                    color: AppColorConstants.mutedBrown,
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
