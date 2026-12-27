import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/home/data/models/home_feed.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_details.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_review.dart';
import 'package:naiyo/features/consumer/home/data/repository/customer_home_repository.dart';
import 'package:naiyo/features/consumer/home/presentation/controllers/customer_home_controller.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_detail_view.dart';

class _FakeHomeRepository implements CustomerHomeRepository {
  @override
  Future<Result<HomeFeed>> getHomeFeed({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    return const ResultError(ServerFailure('offline'));
  }

  @override
  Future<Result<List<SalonStudio>>> getStudios({
    String? location,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    return const Success(<SalonStudio>[]);
  }

  @override
  Future<Result<StudioDetails>> getStudioDetails(String studioId) async {
    return const ResultError(ServerFailure('offline'));
  }

  @override
  Future<Result<StudioReview>> submitStudioReview({
    required String studioId,
    required int rating,
    required String comment,
  }) async {
    return ResultError(ServerFailure('offline'));
  }

  @override
  Future<Result<List<String>>> getSearchSuggestions(String query) async {
    return const Success(<String>[]);
  }

  @override
  Future<Result<List<LocationSuggestion>>> searchLocations(String query) async {
    return const Success(<LocationSuggestion>[]);
  }

  @override
  Future<Result<LocationCoordinates>> resolveLocationCoordinates(
    LocationSuggestion suggestion,
  ) async {
    return const ResultError(ServerFailure('offline'));
  }

  @override
  Future<Result<LocationSuggestion>> getCurrentLocation() async {
    return const ResultError(ServerFailure('offline'));
  }
}

void main() {
  tearDown(Get.reset);

  const studio = SalonStudio(
    id: 'studio-review-test',
    name: 'Maison Noir Grooming',
    isVerified: true,
    rating: 4.9,
    reviewCount: 1,
    distanceKm: 0.6,
    nextSlot: 'Today 4:30 PM',
    startingPrice: 38,
    categories: [StudioCategory.haircutAndFade],
  );

  test('StudioDetails parses dynamic reviews from API payload', () {
    final details = StudioDetails.fromJson({
      'id': 'studio-review-test',
      'name': 'Maison Noir Grooming',
      'reviews': [
        {
          'id': 'review-1',
          'author': 'Priya S.',
          'rating': 5,
          'comment': 'Loved the finish.',
          'createdAt': '2026-12-25T10:00:00Z',
        },
      ],
    });

    expect(details.reviews, hasLength(1));
    expect(details.reviews.first.author, 'Priya S.');
    expect(details.reviews.first.rating, 5);
    expect(details.reviews.first.comment, 'Loved the finish.');
    expect(details.reviews.first.dateLabel, isNotEmpty);
  });

  testWidgets('SalonDetailView shows real reviews without dummy banner', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = Get.put(
      CustomerHomeController(repository: _FakeHomeRepository()),
    );
    controller.studioDetailsCache[studio.id] = const StudioDetails(
      studio: studio,
      services: [],
      barbers: [],
      reviews: [
        StudioReview(
          id: 'review-1',
          author: 'Priya S.',
          rating: 5,
          comment: 'Loved the finish.',
          dateLabel: '2 days ago',
        ),
      ],
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(412, 920),
        minTextAdapt: true,
        splitScreenMode: true,
        fontSizeResolver: FontSizeResolvers.radius,
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.light,
          home: const SalonDetailView(studio: studio),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final verticalScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Priya S.'),
      250,
      scrollable: verticalScrollable,
    );

    expect(find.text('Priya S.'), findsOneWidget);
    expect(find.text('Loved the finish.'), findsOneWidget);
    expect(find.text('DUMMY DATA'), findsNothing);
    expect(find.text('Rohan K.'), findsNothing);
    expect(find.text('Daniel B.'), findsNothing);
  });
}
