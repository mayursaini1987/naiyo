import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_theme.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/views/salon_detail_view.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_banner_image.dart';

void main() {
  tearDown(Get.reset);

  Widget buildApp(SalonStudio studio) {
    return ScreenUtilInit(
      designSize: const Size(412, 920),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: FontSizeResolvers.radius,
      builder: (_, _) => GetMaterialApp(
        theme: AppTheme.light,
        home: SalonDetailView(studio: studio),
      ),
    );
  }

  test(
    'SalonStudioModel parses slider_images separately from image_url and gallery_images',
    () {
      final studio = SalonStudioModel.fromJson({
        'id': 's1',
        'name': 'Test Studio',
        'image_url': 'https://example.com/cover.jpg',
        'gallery_images': [
          'https://example.com/cover.jpg',
          'https://example.com/slider_1.jpg',
          'https://example.com/slider_2.jpg',
        ],
        'slider_images': [
          'https://example.com/slider_1.jpg',
          'https://example.com/slider_2.jpg',
          'https://example.com/slider_1.jpg',
        ],
      });

      expect(studio.imageUrl, 'https://example.com/cover.jpg');
      expect(studio.sliderImages, [
        'https://example.com/slider_1.jpg',
        'https://example.com/slider_2.jpg',
      ]);
      expect(studio.resolvedSliderImages, [
        'https://example.com/slider_1.jpg',
        'https://example.com/slider_2.jpg',
      ]);
    },
  );

  test(
    'SalonStudioModel keeps galleryImages separate from imageUrl when empty',
    () {
      final withoutGallery = SalonStudioModel.fromJson({
        'id': 's1',
        'name': 'Test Studio',
        'imageUrl': 'https://example.com/cover.jpg',
        'galleryImages': const <String>[],
      });

      expect(withoutGallery.imageUrl, 'https://example.com/cover.jpg');
      expect(withoutGallery.galleryImages, isEmpty);
      expect(withoutGallery.sliderImages, isEmpty);
      expect(withoutGallery.resolvedSliderImages, isEmpty);
    },
  );

  test(
    'SalonStudio.resolvedSliderImages prefers sliderImages over galleryImages',
    () {
      const studio = SalonStudio(
        id: 's2',
        name: 'Slider Studio',
        isVerified: true,
        rating: 4.8,
        distanceKm: 1.0,
        nextSlot: '5:00 PM',
        startingPrice: 300,
        categories: [StudioCategory.haircutAndFade],
        imageUrl: 'assets/images/cover.png',
        galleryImages: [
          'assets/images/cover.png',
          'assets/images/storefront.png',
        ],
        sliderImages: [
          'assets/images/slide_1.png',
          ' ',
          'assets/images/slide_2.png',
          'assets/images/slide_1.png',
        ],
        categoryImages: {
          StudioCategory.haircutAndFade: 'assets/images/category.png',
        },
      );

      expect(studio.resolvedSliderImages, [
        'assets/images/slide_1.png',
        'assets/images/slide_2.png',
      ]);
    },
  );

  testWidgets(
    'SalonDetailView shows only slider images and auto-scrolls like home',
    (WidgetTester tester) async {
      const studio = SalonStudio(
        id: 's3',
        name: 'Auto Scroll Studio',
        isVerified: true,
        rating: 4.9,
        distanceKm: 0.8,
        nextSlot: '4:30 PM',
        startingPrice: 250,
        categories: [StudioCategory.haircutAndFade],
        imageUrl: 'assets/images/cover_only.png',
        galleryImages: [
          'assets/images/cover_only.png',
          'assets/images/storefront_only.png',
        ],
        sliderImages: [
          'assets/images/slide_a.png',
          'assets/images/slide_b.png',
        ],
        categoryImages: {
          StudioCategory.haircutAndFade: 'assets/images/category_only.png',
        },
      );

      await tester.pumpWidget(buildApp(studio));
      await tester.pump();

      final pageViewFinder = find.byType(PageView);
      expect(pageViewFinder, findsOneWidget);

      final pageView = tester.widget<PageView>(pageViewFinder);
      expect(pageView.childrenDelegate.estimatedChildCount, 2);

      // First slide should be slide_a, never cover_only, storefront_only, or category_only.
      final firstBanner = tester.widget<HomeBannerImage>(
        find.descendant(
          of: pageViewFinder,
          matching: find.byType(HomeBannerImage),
        ),
      );
      expect(firstBanner.imagePath, 'assets/images/slide_a.png');

      // Advance past the 10s home auto-scroll interval.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      final secondBanner = tester.widget<HomeBannerImage>(
        find.descendant(
          of: pageViewFinder,
          matching: find.byType(HomeBannerImage),
        ),
      );
      expect(secondBanner.imagePath, 'assets/images/slide_b.png');

      // Advance again to verify wrap-around back to slide_a.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      final wrappedBanner = tester.widget<HomeBannerImage>(
        find.descendant(
          of: pageViewFinder,
          matching: find.byType(HomeBannerImage),
        ),
      );
      expect(wrappedBanner.imagePath, 'assets/images/slide_a.png');
    },
  );
}
