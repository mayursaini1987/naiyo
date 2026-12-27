import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/insights_period.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/studio_insights.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/controllers/merchant_insights_controller.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/bookings_bar_chart_card.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/hourly_bookings_chart_card.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/insights_kpi_row.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/insights_period_tabs.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/views/widgets/insights_suggestions_section.dart';

/// Salon Merchant Insights tab presenting an easy-to-read summary of shop performance.
class MerchantInsightsView extends GetView<MerchantInsightsController> {
  const MerchantInsightsView({super.key});

  String _summarySentence(StudioInsights insights) {
    final periodPhrase = switch (insights.period) {
      InsightsPeriod.daily => 'Today',
      InsightsPeriod.weekly => 'This week',
      InsightsPeriod.monthly => 'This month',
    };
    return '$periodPhrase, you earned ${insights.formattedRevenue} from '
        '${insights.completedCuts} bookings (${insights.revenueDelta}).';
  }

  void _showRankingInfo(BuildContext context, String rankingBadge) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColorConstants.border,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: const BoxDecoration(
                      color: AppColorConstants.verifiedBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.emoji_events_outlined,
                      size: 20.r,
                      color: AppColorConstants.verifiedGreen,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      rankingBadge,
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'Your shop is doing better than most nearby salons based on completed bookings, customer ratings, and starting appointments on time.',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  height: 1.45,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 18.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(46.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.insights.value == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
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
                          'Could not load your shop insights.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: () => controller.loadInsights(
                        controller.selectedPeriod.value,
                      ),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final isHourlyChart =
              insights.period == InsightsPeriod.daily ||
              insights.chartTitle.toLowerCase().contains('hour');

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 28.h),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Insights',
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'How your shop is doing',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Material(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(18.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18.r),
                      onTap: () =>
                          _showRankingInfo(context, insights.rankingBadge),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 11.w,
                          vertical: 7.h,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.emoji_events_outlined,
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
                            SizedBox(width: 3.w),
                            Icon(
                              Icons.info_outline_rounded,
                              size: 13.r,
                              color: AppColorConstants.verifiedGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              InsightsPeriodTabs(
                selectedPeriod: controller.selectedPeriod.value,
                onSelect: controller.selectPeriod,
              ),
              SizedBox(height: 14.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColorConstants.secondaryContainer,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: AppColorConstants.dividerSand),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 18.r,
                      color: AppColorConstants.primary,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        _summarySentence(insights),
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.espresso,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.h),
              InsightsKpiRow(insights: insights),
              SizedBox(height: 14.h),
              if (isHourlyChart)
                HourlyBookingsChartCard(
                  key: ValueKey(insights.period),
                  title: insights.chartTitle,
                  dateRangeLabel: insights.dateRangeLabel,
                  bars: insights.bars,
                )
              else
                BookingsBarChartCard(
                  key: ValueKey(insights.period),
                  title: insights.chartTitle,
                  dateRangeLabel: insights.dateRangeLabel,
                  bars: insights.bars,
                ),
              SizedBox(height: 20.h),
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
