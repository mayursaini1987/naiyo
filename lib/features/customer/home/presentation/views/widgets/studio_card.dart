import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/data/models/salon_studio.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';
import 'package:naiyo/features/customer/home/presentation/views/widgets/home_banner_image.dart';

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
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColorConstants.shadowLight,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroGallery(studio, images),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (studio.isVerified)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColorConstants.verifiedBg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 14,
                                color: AppColorConstants.verifiedGreen,
                              ),
                              SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Verified Studio',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption,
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
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: AppColorConstants.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            studio.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: AppFontSizes.subtitle,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  studio.name,
                  style: const TextStyle(
                    fontSize: AppFontSizes.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${studio.distanceMiles.toStringAsFixed(1)} mi · Next slot ${studio.nextSlot}',
                  style: const TextStyle(
                    fontSize: AppFontSizes.label,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColorConstants.border),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cuts from',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '\$${studio.startingPrice}',
                            style: const TextStyle(
                              fontSize: AppFontSizes.titleLarge,
                              fontWeight: FontWeight.w800,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: widget.onBookNow,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Book Now',
                        style: TextStyle(
                          fontSize: AppFontSizes.body,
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
    const galleryHeight = 156.0;
    final activeCategoryLabel = widget.activeCategory == StudioCategory.all
        ? null
        : widget.activeCategory.label;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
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
                top: 12,
                left: 14,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.textPrimary.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      activeCategoryLabel,
                      style: const TextStyle(
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.white,
                      ),
                    ),
                  ),
                ),
              ),
            if (images.length > 1) ...[
              Positioned(
                top: 12,
                right: 14,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.textPrimary.withValues(alpha: 0.68),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${images.length}',
                      style: const TextStyle(
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.white,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(images.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 6,
                        width: isActive ? 16 : 6,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColorConstants.white
                              : AppColorConstants.white.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(4),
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
