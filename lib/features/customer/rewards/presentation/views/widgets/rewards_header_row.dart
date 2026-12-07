import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Header row for Naiyo Rewards with wallet coins badge.
class RewardsHeaderRow extends StatelessWidget {
  const RewardsHeaderRow({
    super.key,
    required this.coinsBalance,
  });

  final int coinsBalance;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Naiyo Rewards',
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
              SizedBox(height: 2),
              Text(
                'Earn wallet coins on every session',
                style: TextStyle(
                  fontSize: AppFontSizes.subtitle,
                  color: AppColorConstants.mutedBrown,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: AppColorConstants.verifiedGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$coinsBalance Coins',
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
    );
  }
}
