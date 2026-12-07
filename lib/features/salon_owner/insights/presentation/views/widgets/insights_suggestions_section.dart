import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/studio_insights.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Suggestions section featuring Partner Membership ranking boost and Local Studio Ads.
class InsightsSuggestionsSection extends StatelessWidget {
  const InsightsSuggestionsSection({
    super.key,
    required this.insights,
    required this.onExploreMembership,
    required this.onRunLocalAds,
  });

  final StudioInsights insights;
  final VoidCallback onExploreMembership;
  final VoidCallback onRunLocalAds;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Suggestions for You',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontFamilyFallback: ['Times New Roman', 'serif'],
            fontSize: AppFontSizes.titleLarge,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.espresso,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColorConstants.cardSurface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.creamBadge,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.workspace_premium_outlined,
                      size: 20,
                      color: AppColorConstants.espresso,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insights.membershipTitle,
                          style: const TextStyle(
                            fontSize: AppFontSizes.bodyLarge,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.espresso,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          insights.membershipDescription,
                          style: const TextStyle(
                            fontSize: AppFontSizes.subtitle,
                            height: 1.4,
                            color: AppColorConstants.mutedBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onExploreMembership,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.espresso,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: const Size.fromHeight(46),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  textStyle: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Explore Partner Membership'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: AppColorConstants.cardSurface,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onRunLocalAds,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.creamBadge,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.campaign_outlined,
                      size: 20,
                      color: AppColorConstants.espresso,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insights.adsTitle,
                          style: const TextStyle(
                            fontSize: AppFontSizes.bodyLarge,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.espresso,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          insights.adsSubtitle,
                          style: const TextStyle(
                            fontSize: AppFontSizes.subtitle,
                            color: AppColorConstants.mutedBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColorConstants.mutedBrown,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
