import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Refer & Earn card showing referral code and Share Link action button.
class ReferEarnCard extends StatelessWidget {
  const ReferEarnCard({
    super.key,
    required this.title,
    required this.description,
    required this.referralCode,
    required this.onShareTap,
  });

  final String title;
  final String description;
  final String referralCode;
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: AppFontSizes.title,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.espresso,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: AppFontSizes.subtitle,
              height: 1.4,
              color: AppColorConstants.mutedBrown,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
            decoration: BoxDecoration(
              color: AppColorConstants.creamBadge,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    referralCode,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppFontSizes.label,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColorConstants.espresso,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onShareTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.espresso,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Share Link',
                    style: TextStyle(
                      fontSize: AppFontSizes.subtitle,
                      fontWeight: FontWeight.w600,
                    ),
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
