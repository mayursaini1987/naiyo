import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/insights_period.dart';
import 'package:naiyo/features/salon_owner/insights/data/models/studio_insights.dart';

/// Contract for fetching studio performance analytics and growth suggestions.
abstract interface class OwnerInsightsRepository {
  Future<Result<StudioInsights>> getInsights(InsightsPeriod period);
}
