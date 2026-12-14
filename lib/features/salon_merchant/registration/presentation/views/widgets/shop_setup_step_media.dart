import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_banner_image.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/onboarding_form_section_card.dart';

/// Step 3: Mandatory salon banner (slider) photos, primary cover banner, and storefront signboard.
class ShopSetupStepMedia extends StatelessWidget {
  const ShopSetupStepMedia({
    super.key,
    required this.primaryBannerUrl,
    required this.storefrontPhotoUrl,
    required this.sliderImages,
    required this.isUploading,
    required this.onPickPrimaryBanner,
    required this.onPickStorefrontPhoto,
    required this.onAddSliderFromGallery,
    required this.onAddSliderFromCamera,
    required this.onRemoveSliderAt,
    required this.onMoveSlider,
    required this.onSliderCategoryChanged,
  });

  final String primaryBannerUrl;
  final String storefrontPhotoUrl;
  final List<StudioSliderImage> sliderImages;
  final bool isUploading;
  final VoidCallback onPickPrimaryBanner;
  final VoidCallback onPickStorefrontPhoto;
  final VoidCallback onAddSliderFromGallery;
  final VoidCallback onAddSliderFromCamera;
  final ValueChanged<int> onRemoveSliderAt;
  final void Function(int oldIndex, int newIndex) onMoveSlider;
  final void Function(int index, String? categoryTag) onSliderCategoryChanged;

  static final List<StudioCategory> _tagCategories = StudioCategory.values
      .where((c) => c != StudioCategory.all)
      .toList();

  @override
  Widget build(BuildContext context) {
    final sliderCount = sliderImages.length;
    final hasEnoughSliders =
        sliderCount >= StudioBannerMedia.minMandatorySliderPhotos;
    final allMandatoryReady =
        primaryBannerUrl.trim().isNotEmpty &&
        storefrontPhotoUrl.trim().isNotEmpty &&
        hasEnoughSliders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: allMandatoryReady
                ? AppColorConstants.verifiedBg
                : AppColorConstants.creamBadge,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: allMandatoryReady
                  ? AppColorConstants.verifiedGreen
                  : AppColorConstants.accent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                allMandatoryReady
                    ? Icons.verified_rounded
                    : Icons.collections_outlined,
                color: allMandatoryReady
                    ? AppColorConstants.verifiedGreen
                    : AppColorConstants.primary,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  allMandatoryReady
                      ? 'Mandatory Salon Banner & Slider photos ready ($sliderCount slider photos)'
                      : 'Mandatory: Upload 1 Cover Banner, 1 Storefront Signboard photo & at least ${StudioBannerMedia.minMandatorySliderPhotos} Banner Slider photos ($sliderCount/${StudioBannerMedia.minMandatorySliderPhotos}).',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        OnboardingFormSectionCard(
          title: '1. Primary Cover Banner *',
          subtitle:
              'Shown on nearby search cards and as the lead image in your salon slider.',
          children: [
            HomeBannerImage(
              imagePath: primaryBannerUrl,
              height: 150.h,
              borderRadius: BorderRadius.circular(16.r),
              fallbackLabel: 'Upload primary cover banner',
            ),
            SizedBox(height: 12.h),
            OutlinedButton.icon(
              onPressed: isUploading ? null : onPickPrimaryBanner,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                primaryBannerUrl.isEmpty
                    ? 'Upload Cover Banner *'
                    : 'Change Cover Banner',
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        OnboardingFormSectionCard(
          title:
              '2. Banner Slider Photos ($sliderCount/${StudioBannerMedia.minMandatorySliderPhotos}+ Mandatory) *',
          subtitle:
              'Customers swipe through these banners on your Salon Detail screen.',
          children: [
            if (sliderImages.isNotEmpty) ...[
              _SliderPreviewCarousel(sliderImages: sliderImages),
              SizedBox(height: 12.h),
            ],
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isUploading || sliderCount >= 10
                        ? null
                        : onAddSliderFromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Add From Gallery'),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isUploading || sliderCount >= 10
                        ? null
                        : onAddSliderFromCamera,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            if (sliderImages.isNotEmpty) ...[
              SizedBox(height: 14.h),
              ...List.generate(sliderImages.length, (index) {
                final slide = sliderImages[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 10.h),
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.surface,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColorConstants.border),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 68.w,
                        height: 52.h,
                        child: HomeBannerImage(
                          imagePath: slide.imageUrl,
                          height: 52.h,
                          borderRadius: BorderRadius.circular(10.r),
                          showBottomScrim: false,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: slide.categoryTag,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Slide ${index + 1} Tag',
                            isDense: true,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                'General Interior',
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption.sp,
                                ),
                              ),
                            ),
                            ..._tagCategories.map(
                              (cat) => DropdownMenuItem<String?>(
                                value: cat.name,
                                child: Text(
                                  cat.label,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (tag) =>
                              onSliderCategoryChanged(index, tag),
                        ),
                      ),
                      if (index > 0)
                        IconButton(
                          onPressed: () => onMoveSlider(index, index - 1),
                          icon: Icon(Icons.arrow_upward_rounded, size: 18.r),
                          tooltip: 'Move earlier',
                        ),
                      if (index < sliderImages.length - 1)
                        IconButton(
                          onPressed: () => onMoveSlider(index, index + 1),
                          icon: Icon(Icons.arrow_downward_rounded, size: 18.r),
                          tooltip: 'Move later',
                        ),
                      IconButton(
                        onPressed: () => onRemoveSliderAt(index),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 18.r,
                          color: AppColorConstants.error,
                        ),
                        tooltip: 'Remove slide',
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
        SizedBox(height: 16.h),
        OnboardingFormSectionCard(
          title: '3. Storefront Exterior Signboard Photo *',
          subtitle:
              'Clear outside photo showing your salon name board for physical verification.',
          children: [
            HomeBannerImage(
              imagePath: storefrontPhotoUrl,
              height: 130.h,
              borderRadius: BorderRadius.circular(16.r),
              fallbackLabel: 'Upload exterior signboard photo',
            ),
            SizedBox(height: 12.h),
            OutlinedButton.icon(
              onPressed: isUploading ? null : onPickStorefrontPhoto,
              icon: const Icon(Icons.store_mall_directory_outlined),
              label: Text(
                storefrontPhotoUrl.isEmpty
                    ? 'Upload Storefront Photo *'
                    : 'Change Storefront Photo',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SliderPreviewCarousel extends StatefulWidget {
  const _SliderPreviewCarousel({required this.sliderImages});

  final List<StudioSliderImage> sliderImages;

  @override
  State<_SliderPreviewCarousel> createState() => _SliderPreviewCarouselState();
}

class _SliderPreviewCarouselState extends State<_SliderPreviewCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140.h,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.sliderImages.length,
        itemBuilder: (_, idx) => Padding(
          padding: EdgeInsets.only(right: 10.w),
          child: Stack(
            fit: StackFit.expand,
            children: [
              HomeBannerImage(
                imagePath: widget.sliderImages[idx].imageUrl,
                height: 140.h,
                borderRadius: BorderRadius.circular(16.r),
              ),
              Positioned(
                top: 8.h,
                left: 8.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.espresso.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'Slide ${idx + 1}',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
