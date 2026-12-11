import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/home/data/models/treatment_showcase.dart';

/// Category filter pills and swipeable treatment showcase carousel displayed
/// above the Nearby Studios list on Customer Home.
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
  late final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void didUpdateWidget(covariant TreatmentShowcaseSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategory != widget.selectedCategory ||
        _currentPage >= widget.items.length) {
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
    final items = widget.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryTabsRow(
          selectedCategory: widget.selectedCategory,
          onSelect: widget.onSelectCategory,
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 204,
              width: double.infinity,
              child: PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(items.length, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3.5),
                height: 5,
                width: isActive ? 18 : 5,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColorConstants.espresso
                      : AppColorConstants.barRegular,
                  borderRadius: BorderRadius.circular(4),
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
      height: 38,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: List.generate(TreatmentCategory.values.length, (index) {
            final category = TreatmentCategory.values[index];
            final isSelected = category == selectedCategory;

            return Padding(
              padding: EdgeInsets.only(
                right: index == TreatmentCategory.values.length - 1 ? 0 : 8,
              ),
              child: Material(
                color: isSelected
                    ? AppColorConstants.espresso
                    : AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onSelect(category),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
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
                          fontSize: AppFontSizes.subtitle,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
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
        DecoratedBox(
          decoration: BoxDecoration(color: item.backdropColor),
        ),
        Image.asset(
          item.imagePath,
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
          errorBuilder: (_, _, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  item.backdropColor,
                  AppColorConstants.espresso,
                ],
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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 185),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppFontSizes.heading,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: AppColorConstants.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.label,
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
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: onBookNow,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Text(
                          'Book Now',
                          style: TextStyle(
                            fontSize: AppFontSizes.label,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.espresso,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Tooltip(
                    message:
                        isFavorite ? 'Remove favorite' : 'Favorite treatment',
                    child: Material(
                      color: AppColorConstants.white.withValues(alpha: 0.22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color:
                              AppColorConstants.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onToggleFavorite,
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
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
