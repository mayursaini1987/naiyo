import 'package:naiyo/features/customer/home/domain/entities/studio_category.dart';

/// Filter criteria applied to nearby studios on Customer Home.
class StudioFilter {
  const StudioFilter({
    this.category = StudioCategory.all,
    this.query = '',
    this.minRating = 0.0,
    this.onlyOpenNow = false,
  });

  final StudioCategory category;
  final String query;
  final double minRating;
  final bool onlyOpenNow;

  bool get hasActiveExtraFilters => minRating > 0.0 || onlyOpenNow;

  StudioFilter copyWith({
    StudioCategory? category,
    String? query,
    double? minRating,
    bool? onlyOpenNow,
  }) {
    return StudioFilter(
      category: category ?? this.category,
      query: query ?? this.query,
      minRating: minRating ?? this.minRating,
      onlyOpenNow: onlyOpenNow ?? this.onlyOpenNow,
    );
  }
}
