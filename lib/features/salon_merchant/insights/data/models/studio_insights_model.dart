import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/insights_period.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/studio_insights.dart';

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

  factory StudioInsightsModel.fromJson(
    Map<String, dynamic> json, {
    required InsightsPeriod fallbackPeriod,
  }) {
    final rawPeriod = parseJsonString(json['period']).toLowerCase();
    final period = switch (rawPeriod) {
      'daily' || 'day' => InsightsPeriod.daily,
      'monthly' || 'month' => InsightsPeriod.monthly,
      'weekly' || 'week' => InsightsPeriod.weekly,
      _ => fallbackPeriod,
    };

    final rawBars = json['bars'] as List<dynamic>? ?? const [];
    final bars = rawBars.whereType<Map<dynamic, dynamic>>().map((item) {
      final map = Map<String, dynamic>.from(item);
      final rawHighlight =
          parseJsonString(map['highlight'], 'regular').toLowerCase();
      final highlight = switch (rawHighlight) {
        'peak' => BarHighlight.peak,
        'current' => BarHighlight.current,
        _ => BarHighlight.regular,
      };
      return BookingBarPoint(
        label: parseJsonString(map['label']),
        value: parseJsonInt(map['value']),
        highlight: highlight,
      );
    }).toList();

    final revenue = parseJsonDouble(json['revenue']);
    return StudioInsightsModel(
      period: period,
      rankingBadge: parseJsonString(json['rankingBadge'], 'Top 5% Local'),
      revenueLabel: parseJsonString(
        json['revenueLabel'],
        '${period.label} Revenue',
      ),
      formattedRevenue: parseJsonString(
        json['formattedRevenue'],
        '\$${revenue.toStringAsFixed(0)}',
      ),
      revenueDelta: parseJsonString(json['revenueDelta'], '+0% vs prior'),
      completedCuts: parseJsonInt(
        json['completedCuts'] ?? json['totalBookings'],
      ),
      onTimeSyncText: parseJsonString(json['onTimeSyncText'], '98% on-time sync'),
      chartTitle: parseJsonString(json['chartTitle'], 'Bookings'),
      dateRangeLabel: parseJsonString(json['dateRangeLabel'], period.label),
      bars: bars,
      membershipTitle: parseJsonString(
        json['membershipTitle'],
        'Unlock Top 3 Studio Ranking',
      ),
      membershipDescription: parseJsonString(
        json['membershipDescription'],
        'Naiyo Partner Membership boosts your studio in local search & Ads.',
      ),
      adsTitle: parseJsonString(json['adsTitle'], 'Run Local Studio Ads'),
      adsSubtitle: parseJsonString(
        json['adsSubtitle'],
        'Reach 1,200+ nearby clients',
      ),
    );
  }
}
