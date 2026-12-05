import 'package:naiyo/features/salon_owner/insights/data/models/studio_insights.dart';

class StudioInsightsModel extends StudioInsights {
  const StudioInsightsModel({
    required super.period,
    required super.rankingBadge,
    required super.revenueLabel,
    required super.formattedRevenue,
    required super.revenueDelta,
    required super.completedCuts,
    required super.onTimeSyncText,
    required super.chartTitle,
    required super.dateRangeLabel,
    required super.bars,
    required super.membershipTitle,
    required super.membershipDescription,
    required super.adsTitle,
    required super.adsSubtitle,
  });
}
