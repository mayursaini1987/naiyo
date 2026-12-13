import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/data/models/promo_offer.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_banner_image.dart';

/// Featured offer card displaying the privilege banner image, editorial title, and promo code.
class FeaturedOfferCard extends StatelessWidget {
  const FeaturedOfferCard({
    super.key,
    required this.offer,
    required this.onCodeTap,
    this.selectedCategory = StudioCategory.all,
    this.variationIndex = 0,
  });

  final PromoOffer offer;
  final VoidCallback onCodeTap;
  final StudioCategory selectedCategory;
  final int variationIndex;

  @override
  Widget build(BuildContext context) {
    final bannerImage = offer.resolveImage(
      category: selectedCategory,
      variationIndex: variationIndex,
    );
    final badgeLabel = selectedCategory == StudioCategory.all
        ? 'Featured Ritual'
        : selectedCategory.label;

    return Container(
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
          Stack(
            children: [
              HomeBannerImage(
                imagePath: bannerImage,
                height: 132.h,
                fallbackIcon: Icons.spa_outlined,
                fallbackLabel: offer.eyebrow,
              ),
              Positioned(
                top: 12.h,
                left: 14.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.textPrimary.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 12.r,
                        color: AppColorConstants.secondaryContainer,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        badgeLabel,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.eyebrow,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        offer.title,
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: onCodeTap,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.secondaryContainer,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          offer.promoCode,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColorConstants.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  offer.subtitle,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    height: 1.35,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
