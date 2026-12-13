import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/insights_period.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/studio_insights.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/studio_insights_model.dart';
import 'package:naiyo/features/salon_merchant/insights/data/repository/merchant_insights_repository.dart';

final class MerchantInsightsRepositoryImpl implements MerchantInsightsRepository {
  MerchantInsightsRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

  @override
  Future<Result<StudioInsights>> getInsights(InsightsPeriod period) async {
    final api = _api;
    if (api != null) {
      final response = await api.get(
        ApiEndpoints.insights,
        queryParameters: {'period': period.name},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) => Success(
          StudioInsightsModel.fromJson(
            extractApiMap(envelope),
            fallbackPeriod: period,
          ),
        ),
      );
    }

    try {
      final insights = switch (period) {
        InsightsPeriod.daily => const StudioInsightsModel(
            period: InsightsPeriod.daily,
            rankingBadge: 'Top 5% SoHo',
            revenueLabel: 'Daily Revenue',
            formattedRevenue: '\$540',
            revenueDelta: '+9% vs yesterday',
            completedCuts: 12,
            onTimeSyncText: '100% on-time sync',
            chartTitle: 'Hourly Bookings',
            dateRangeLabel: 'Today · Dec 5',
            bars: [
              BookingBarPoint(label: '10a', value: 2),
              BookingBarPoint(label: '12p', value: 4),
              BookingBarPoint(label: '2p', value: 3),
              BookingBarPoint(
                label: '4p',
                value: 5,
                highlight: BarHighlight.current,
              ),
              BookingBarPoint(
                label: '6p',
                value: 6,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(label: '8p', value: 3),
            ],
            membershipTitle: 'Unlock Top 3 Studio Ranking',
            membershipDescription:
                'Naiyo Partner Membership boosts your studio in SoHo search & Ads.',
            adsTitle: 'Run Local Studio Ads',
            adsSubtitle: 'Reach 1,200+ nearby clients',
          ),
        InsightsPeriod.weekly => const StudioInsightsModel(
            period: InsightsPeriod.weekly,
            rankingBadge: 'Top 5% SoHo',
            revenueLabel: 'Weekly Revenue',
            formattedRevenue: '\$3,420',
            revenueDelta: '+14% vs last week',
            completedCuts: 76,
            onTimeSyncText: '98% on-time sync',
            chartTitle: 'Daily Bookings',
            dateRangeLabel: 'Nov 29 – Dec 5',
            bars: [
              BookingBarPoint(label: 'M', value: 7),
              BookingBarPoint(label: 'T', value: 10),
              BookingBarPoint(label: 'W', value: 8),
              BookingBarPoint(label: 'T', value: 12),
              BookingBarPoint(
                label: 'F',
                value: 15,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(
                label: 'S',
                value: 17,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(
                label: 'S',
                value: 10,
                highlight: BarHighlight.current,
              ),
            ],
            membershipTitle: 'Unlock Top 3 Studio Ranking',
            membershipDescription:
                'Naiyo Partner Membership boosts your studio in SoHo search & Ads.',
            adsTitle: 'Run Local Studio Ads',
            adsSubtitle: 'Reach 1,200+ nearby clients',
          ),
        InsightsPeriod.monthly => const StudioInsightsModel(
            period: InsightsPeriod.monthly,
            rankingBadge: 'Top 5% SoHo',
            revenueLabel: 'Monthly Revenue',
            formattedRevenue: '\$14,280',
            revenueDelta: '+18% vs last month',
            completedCuts: 312,
            onTimeSyncText: '97% on-time sync',
            chartTitle: 'Weekly Bookings',
            dateRangeLabel: 'Nov 2026',
            bars: [
              BookingBarPoint(label: 'W1', value: 64),
              BookingBarPoint(label: 'W2', value: 72),
              BookingBarPoint(
                label: 'W3',
                value: 84,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(
                label: 'W4',
                value: 92,
                highlight: BarHighlight.current,
              ),
            ],
            membershipTitle: 'Unlock Top 3 Studio Ranking',
            membershipDescription:
                'Naiyo Partner Membership boosts your studio in SoHo search & Ads.',
            adsTitle: 'Run Local Studio Ads',
            adsSubtitle: 'Reach 1,200+ nearby clients',
          ),
      };
      return Success(insights);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load studio insights: $e'));
    }
  }
}
