import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/controllers/merchant_insights_controller.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/bookings_bar_chart_card.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/insights_kpi_row.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/insights_period_tabs.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/insights_suggestions_section.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Merchant Insights tab presenting Daily/Weekly/Monthly stats and Membership/Ads suggestions.
class MerchantInsightsView extends GetView<MerchantInsightsController> {
  const MerchantInsightsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.insights.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final insights = controller.insights.value;
          if (insights == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load insights.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: () => controller.loadInsights(
                        controller.selectedPeriod.value,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Studio Insights',
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Performance & local ranking',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.verifiedBg,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.trending_up_rounded,
                          size: 14.r,
                          color: AppColorConstants.verifiedGreen,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          insights.rankingBadge,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              InsightsPeriodTabs(
                selectedPeriod: controller.selectedPeriod.value,
                onSelect: controller.selectPeriod,
              ),
              SizedBox(height: 18.h),
              InsightsKpiRow(insights: insights),
              SizedBox(height: 16.h),
              BookingsBarChartCard(
                title: insights.chartTitle,
                dateRangeLabel: insights.dateRangeLabel,
                bars: insights.bars,
              ),
              SizedBox(height: 22.h),
              InsightsSuggestionsSection(
                insights: insights,
                onExploreMembership: () =>
                    Get.toNamed<void>(AppRoutes.merchantPartnerMembership),
                onRunLocalAds: () =>
                    Get.toNamed<void>(AppRoutes.merchantLocalAds),
              ),
            ],
          );
        }),
      ),
    );
  }
}
