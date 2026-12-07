import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card displaying a nearby salon studio with rating, distance, next slot, price, and Book Now CTA.
class StudioCard extends StatelessWidget {
  const StudioCard({
    super.key,
    required this.studio,
    required this.onBookNow,
  });

  final SalonStudio studio;
  final VoidCallback onBookNow;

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
          const SizedBox(height: 140),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (studio.isVerified)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColorConstants.verifiedBg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 14,
                                color: AppColorConstants.verifiedGreen,
                              ),
                              SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Verified Studio',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.verifiedGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.creamBadge,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: AppColorConstants.espresso,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            studio.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: AppFontSizes.subtitle,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.espresso,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  studio.name,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: AppFontSizes.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${studio.distanceMiles.toStringAsFixed(1)} mi · Next slot ${studio.nextSlot}',
                  style: const TextStyle(
                    fontSize: AppFontSizes.label,
                    color: AppColorConstants.mutedBrown,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColorConstants.dividerWarm),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cuts from',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption,
                              color: AppColorConstants.mutedBrown,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '\$${studio.startingPrice}',
                            style: const TextStyle(
                              fontSize: AppFontSizes.titleLarge,
                              fontWeight: FontWeight.w800,
                              color: AppColorConstants.espresso,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: onBookNow,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.espresso,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Book Now',
                        style: TextStyle(
                          fontSize: AppFontSizes.body,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
