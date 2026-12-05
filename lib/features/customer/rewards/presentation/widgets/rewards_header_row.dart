import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';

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
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Earn wallet coins on every session',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: AppColors.verifiedGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$coinsBalance Coins',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
