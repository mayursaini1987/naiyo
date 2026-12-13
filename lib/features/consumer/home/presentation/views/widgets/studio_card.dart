import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/consumer/home/data/models/studio_category.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_banner_image.dart';

/// Card displaying a nearby salon studio with dynamic swipeable imagery, rating,
/// distance, next slot, price, and Book Now CTA.
class StudioCard extends StatefulWidget {
  const StudioCard({
    super.key,
    required this.studio,
    required this.onBookNow,
    this.onTap,
    this.activeCategory = StudioCategory.all,
  });

  final SalonStudio studio;
  final VoidCallback onBookNow;
  final VoidCallback? onTap;
  final StudioCategory activeCategory;

  @override
  State<StudioCard> createState() => _StudioCardState();
}

class _StudioCardState extends State<StudioCard> {
  late final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void didUpdateWidget(covariant StudioCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeCategory != widget.activeCategory ||
        oldWidget.studio.id != widget.studio.id) {
      _currentPage = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studio = widget.studio;
    final images = studio.imagesForCategory(widget.activeCategory);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColorConstants.cardSurface,
          borderRadius: BorderRadius.circular(26.r),
          boxShadow: [
            BoxShadow(
              color: AppColorConstants.shadowLight,
              blurRadius: 16.r,
              offset: Offset(0, 6.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroGallery(studio, images),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (studio.isVerified)
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColorConstants.verifiedBg,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 14.r,
                                color: AppColorConstants.verifiedGreen,
                              ),
                              SizedBox(width: 5.w),
                              Flexible(
                                child: Text(
                                  'Verified Studio',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorConstants.verifiedGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 11.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.secondaryContainer,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 15.r,
                            color: AppColorConstants.primary,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            studio.rating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  studio.name,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${studio.distanceMiles.toStringAsFixed(1)} mi · Next slot ${studio.nextSlot}',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(height: 14.h),
                const Divider(height: 1, color: AppColorConstants.border),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cuts from',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '\$${studio.startingPrice}',
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    ElevatedButton(
                      onPressed: widget.onBookNow,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: Size(0, 44.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 22.w,
                          vertical: 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Book Now',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildHeroGallery(SalonStudio studio, List<String> images) {
    final galleryHeight = 156.h;
    final activeCategoryLabel = widget.activeCategory == StudioCategory.all
        ? null
        : widget.activeCategory.label;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      child: SizedBox(
        height: galleryHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (images.length <= 1)
              HomeBannerImage(
                imagePath: images.isEmpty ? null : images.first,
                height: galleryHeight,
                borderRadius: BorderRadius.zero,
                fallbackIcon: Icons.storefront_rounded,
                fallbackLabel: studio.name,
              )
            else
              PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (_, index) => HomeBannerImage(
                  imagePath: images[index],
                  height: galleryHeight,
                  borderRadius: BorderRadius.zero,
                  fallbackIcon: Icons.storefront_rounded,
                  fallbackLabel: studio.name,
                ),
              ),
            if (activeCategoryLabel != null)
              Positioned(
                top: 12.h,
                left: 14.w,
                child: IgnorePointer(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.textPrimary.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      activeCategoryLabel,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.white,
                      ),
                    ),
                  ),
                ),
              ),
            if (images.length > 1) ...[
              Positioned(
                top: 12.h,
                right: 14.w,
                child: IgnorePointer(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.textPrimary.withValues(alpha: 0.68),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${images.length}',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.white,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 10.h,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(images.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.symmetric(horizontal: 3.w),
                        height: 6.h,
                        width: isActive ? 16.w : 6.w,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColorConstants.white
                              : AppColorConstants.white.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
