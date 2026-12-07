import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/controllers/owner_insights_controller.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/views/widgets/bookings_bar_chart_card.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/views/widgets/insights_kpi_row.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/views/widgets/insights_period_tabs.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/views/widgets/insights_suggestions_section.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Insights tab presenting Daily/Weekly/Monthly stats and Membership/Ads suggestions.
class OwnerInsightsView extends GetView<OwnerInsightsController> {
  const OwnerInsightsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.insights.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.espresso),
            );
          }

          final insights = controller.insights.value;
          if (insights == null) {
            return Center(
              child: Text(
                controller.errorMessage.value ?? 'Unable to load insights.',
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Studio Insights',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontFamilyFallback: ['Times New Roman', 'serif'],
                            fontSize: AppFontSizes.pageTitle,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.espresso,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Performance & local ranking',
                          style: TextStyle(
                            fontSize: AppFontSizes.subtitle,
                            color: AppColorConstants.mutedBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.verifiedBg,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.trending_up_rounded,
                          size: 14,
                          color: AppColorConstants.verifiedGreen,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          insights.rankingBadge,
                          style: const TextStyle(
                            fontSize: AppFontSizes.micro,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              InsightsPeriodTabs(
                selectedPeriod: controller.selectedPeriod.value,
                onSelect: controller.selectPeriod,
              ),
              const SizedBox(height: 18),
              InsightsKpiRow(insights: insights),
              const SizedBox(height: 16),
              BookingsBarChartCard(
                title: insights.chartTitle,
                dateRangeLabel: insights.dateRangeLabel,
                bars: insights.bars,
              ),
              const SizedBox(height: 22),
              InsightsSuggestionsSection(
                insights: insights,
                onExploreMembership: () => _showMessage(
                  context,
                  'Partner Membership plans coming soon',
                ),
                onRunLocalAds: () => _showMessage(
                  context,
                  'Local Studio Ads campaign builder coming soon',
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
