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
            rankingBadge: 'Top 5% in SoHo',
            revenueLabel: 'Earnings',
            formattedRevenue: '₹540',
            revenueDelta: '+9% vs yesterday',
            completedCuts: 12,
            onTimeSyncText: '100% started on time',
            chartTitle: 'Bookings by Hour',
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
            membershipTitle: 'Show Up Higher in Search',
            membershipDescription:
                'Get more local customers by appearing near the top when people search nearby.',
            adsTitle: 'Promote Your Shop Nearby',
            adsSubtitle: 'Reach 1,200+ customers around your shop',
          ),
        InsightsPeriod.weekly => const StudioInsightsModel(
            period: InsightsPeriod.weekly,
            rankingBadge: 'Top 5% in SoHo',
            revenueLabel: 'Earnings',
            formattedRevenue: '₹3,420',
            revenueDelta: '+14% vs last week',
            completedCuts: 76,
            onTimeSyncText: '98% started on time',
            chartTitle: 'Bookings by Day',
            dateRangeLabel: 'Nov 29 – Dec 5',
            bars: [
              BookingBarPoint(label: 'Mon', value: 7),
              BookingBarPoint(label: 'Tue', value: 10),
              BookingBarPoint(label: 'Wed', value: 8),
              BookingBarPoint(label: 'Thu', value: 12),
              BookingBarPoint(
                label: 'Fri',
                value: 15,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(
                label: 'Sat',
                value: 17,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(
                label: 'Sun',
                value: 10,
                highlight: BarHighlight.current,
              ),
            ],
            membershipTitle: 'Show Up Higher in Search',
            membershipDescription:
                'Get more local customers by appearing near the top when people search nearby.',
            adsTitle: 'Promote Your Shop Nearby',
            adsSubtitle: 'Reach 1,200+ customers around your shop',
          ),
        InsightsPeriod.monthly => const StudioInsightsModel(
            period: InsightsPeriod.monthly,
            rankingBadge: 'Top 5% in SoHo',
            revenueLabel: 'Earnings',
            formattedRevenue: '₹14,280',
            revenueDelta: '+18% vs last month',
            completedCuts: 312,
            onTimeSyncText: '97% started on time',
            chartTitle: 'Bookings by Week',
            dateRangeLabel: 'Nov 2026',
            bars: [
              BookingBarPoint(label: 'Wk 1', value: 64),
              BookingBarPoint(label: 'Wk 2', value: 72),
              BookingBarPoint(
                label: 'Wk 3',
                value: 84,
                highlight: BarHighlight.peak,
              ),
              BookingBarPoint(
                label: 'Wk 4',
                value: 92,
                highlight: BarHighlight.current,
              ),
            ],
            membershipTitle: 'Show Up Higher in Search',
            membershipDescription:
                'Get more local customers by appearing near the top when people search nearby.',
            adsTitle: 'Promote Your Shop Nearby',
            adsSubtitle: 'Reach 1,200+ customers around your shop',
          ),
      };
      return Success(insights);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load studio insights: $e'));
    }
  }
}
