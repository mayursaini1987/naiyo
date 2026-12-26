import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';
import 'package:naiyo/features/consumer/home/data/models/treatment_showcase.dart';

/// Category filter pills and swipeable treatment showcase carousel displayed
/// above the Nearby Studios list on Consumer Home.
class TreatmentShowcaseSection extends StatefulWidget {
  const TreatmentShowcaseSection({
    super.key,
    required this.selectedCategory,
    required this.items,
    required this.favoriteIds,
    required this.onSelectCategory,
    required this.onToggleFavorite,
    required this.onBookNow,
  });

  final TreatmentCategory selectedCategory;
  final List<TreatmentShowcaseItem> items;
  final Set<String> favoriteIds;
  final ValueChanged<TreatmentCategory> onSelectCategory;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<TreatmentShowcaseItem> onBookNow;

  @override
  State<TreatmentShowcaseSection> createState() =>
      _TreatmentShowcaseSectionState();
}

class _TreatmentShowcaseSectionState extends State<TreatmentShowcaseSection> {
  static const Duration _autoScrollInterval = Duration(seconds: 10);
  static const Duration _autoScrollDuration = Duration(milliseconds: 450);

  late final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    _restartAutoScroll();
  }

  @override
  void didUpdateWidget(covariant TreatmentShowcaseSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final categoryChanged =
        oldWidget.selectedCategory != widget.selectedCategory;
    final itemCountChanged = oldWidget.items.length != widget.items.length;
    if (categoryChanged || _currentPage >= widget.items.length) {
      _currentPage = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
    if (categoryChanged || itemCountChanged) {
      _restartAutoScroll();
    }
  }

  void _restartAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    if (widget.items.length < 2) return;

    _autoScrollTimer = Timer.periodic(_autoScrollInterval, (_) {
      if (!mounted || !_pageController.hasClients || widget.items.isEmpty) {
        return;
      }
      final nextIndex = (_currentPage + 1) % widget.items.length;
      _pageController.animateToPage(
        nextIndex,
        duration: _autoScrollDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryTabsRow(
          selectedCategory: widget.selectedCategory,
          onSelect: widget.onSelectCategory,
        ),
        if (items.isNotEmpty) ...[
          SizedBox(height: 10.h),
          const DummyDataBanner(
            compact: true,
            reason: 'No treatment showcase API endpoint available.',
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(22.r),
            child: SizedBox(
              height: 204.h,
              width: double.infinity,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is UserScrollNotification) {
                    _restartAutoScroll();
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: items.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return _TreatmentBannerCard(
                      item: item,
                      isFavorite: widget.favoriteIds.contains(item.id),
                      onBookNow: () => widget.onBookNow(item),
                      onToggleFavorite: () => widget.onToggleFavorite(item.id),
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(items.length, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: EdgeInsets.symmetric(horizontal: 3.5.w),
                height: 5.h,
                width: isActive ? 18.w : 5.w,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColorConstants.espresso
                      : AppColorConstants.barRegular,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _CategoryTabsRow extends StatelessWidget {
  const _CategoryTabsRow({
    required this.selectedCategory,
    required this.onSelect,
  });

  final TreatmentCategory selectedCategory;
  final ValueChanged<TreatmentCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: List.generate(TreatmentCategory.values.length, (index) {
            final category = TreatmentCategory.values[index];
            final isSelected = category == selectedCategory;

            return Padding(
              padding: EdgeInsets.only(
                right: index == TreatmentCategory.values.length - 1 ? 0 : 8.w,
              ),
              child: Material(
                color: isSelected
                    ? AppColorConstants.espresso
                    : AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22.r),
                  onTap: () => onSelect(category),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColorConstants.espresso
                            : AppColorConstants.dividerWarm,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        category.label,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColorConstants.white
                              : AppColorConstants.espresso,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _TreatmentBannerCard extends StatelessWidget {
  const _TreatmentBannerCard({
    required this.item,
    required this.isFavorite,
    required this.onBookNow,
    required this.onToggleFavorite,
  });

  final TreatmentShowcaseItem item;
  final bool isFavorite;
  final VoidCallback onBookNow;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(color: item.backdropColor)),
        Image.asset(
          item.imagePath,
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
          errorBuilder: (_, _, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [item.backdropColor, AppColorConstants.espresso],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                item.backdropColor.withValues(alpha: 0.94),
                item.backdropColor.withValues(alpha: 0.72),
                item.backdropColor.withValues(alpha: 0.14),
                AppColorConstants.transparent,
              ],
              stops: const [0.0, 0.36, 0.66, 1.0],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 18.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 185.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: AppColorConstants.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w400,
                        height: 1.32,
                        color: AppColorConstants.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: AppColorConstants.creamBadge,
                    borderRadius: BorderRadius.circular(22.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.r),
                      onTap: onBookNow,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 10.h,
                        ),
                        child: Text(
                          'Book Now',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.espresso,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Tooltip(
                    message: isFavorite
                        ? 'Remove favorite'
                        : 'Favorite treatment',
                    child: Material(
                      color: AppColorConstants.white.withValues(alpha: 0.22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        side: BorderSide(
                          color: AppColorConstants.white.withValues(
                            alpha: 0.28,
                          ),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14.r),
                        onTap: onToggleFavorite,
                        child: SizedBox(
                          width: 40.r,
                          height: 40.r,
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20.r,
                            color: isFavorite
                                ? AppColorConstants.primary
                                : AppColorConstants.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
