import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/insights_period.dart';

/// Domain entity containing studio KPI metrics, chart bars, and growth suggestions.
class StudioInsights {
  const StudioInsights({
    required this.period,
    required this.rankingBadge,
    required this.revenueLabel,
    required this.formattedRevenue,
    required this.revenueDelta,
    required this.completedCuts,
    required this.onTimeSyncText,
    required this.chartTitle,
    required this.dateRangeLabel,
    required this.bars,
    required this.membershipTitle,
    required this.membershipDescription,
    required this.adsTitle,
    required this.adsSubtitle,
  });

  final InsightsPeriod period;
  final String rankingBadge;
  final String revenueLabel;
  final String formattedRevenue;
  final String revenueDelta;
  final int completedCuts;
  final String onTimeSyncText;
  final String chartTitle;
  final String dateRangeLabel;
  final List<BookingBarPoint> bars;
  final String membershipTitle;
  final String membershipDescription;
  final String adsTitle;
  final String adsSubtitle;
}
