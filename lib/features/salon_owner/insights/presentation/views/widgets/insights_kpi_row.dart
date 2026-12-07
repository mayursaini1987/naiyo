import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/studio_insights.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Side-by-side Revenue and Completed Cuts KPI summary cards.
class InsightsKpiRow extends StatelessWidget {
  const InsightsKpiRow({
    super.key,
    required this.insights,
  });

  final StudioInsights insights;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            label: insights.revenueLabel,
            value: insights.formattedRevenue,
            footer: insights.revenueDelta,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KpiCard(
            label: 'Completed Cuts',
            value: '${insights.completedCuts}',
            footer: insights.onTimeSyncText,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.footer,
  });

  final String label;
  final String value;
  final String footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppFontSizes.subtitle,
              color: AppColorConstants.mutedBrown,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: AppFontSizes.pageTitle,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.espresso,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            footer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w600,
              color: AppColorConstants.verifiedGreen,
            ),
          ),
        ],
      ),
    );
  }
}
