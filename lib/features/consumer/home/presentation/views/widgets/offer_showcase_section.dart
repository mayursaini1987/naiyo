import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/home/data/models/offer_showcase.dart';
import 'package:naiyo/features/consumer/home/data/models/promo_offer.dart';

/// Audience filter pills and swipeable carousel of admin-managed offers on Home.
class OfferShowcaseSection extends StatefulWidget {
  const OfferShowcaseSection({
    super.key,
    required this.offers,
    required this.availableAudiences,
    required this.selectedAudience,
    required this.favoriteIds,
    required this.onSelectAudience,
    required this.onToggleFavorite,
    required this.onBookNow,
  });

  final List<PromoOffer> offers;
  final List<OfferAudience> availableAudiences;
  final OfferAudience selectedAudience;
  final Set<String> favoriteIds;
  final ValueChanged<OfferAudience> onSelectAudience;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<PromoOffer> onBookNow;

  @override
  State<OfferShowcaseSection> createState() => _OfferShowcaseSectionState();
}

class _OfferShowcaseSectionState extends State<OfferShowcaseSection> {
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
  void didUpdateWidget(covariant OfferShowcaseSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final audienceChanged =
        oldWidget.selectedAudience != widget.selectedAudience;
    final offersChanged =
        oldWidget.offers.length != widget.offers.length ||
        !_sameOfferIds(oldWidget.offers, widget.offers);
    if (audienceChanged ||
        offersChanged ||
        _currentPage >= widget.offers.length) {
      _currentPage = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
    if (audienceChanged || offersChanged) {
      _restartAutoScroll();
    }
  }

  bool _sameOfferIds(List<PromoOffer> previous, List<PromoOffer> next) {
    if (previous.length != next.length) return false;
    for (var i = 0; i < previous.length; i++) {
      if (previous[i].id != next[i].id) return false;
    }
    return true;
  }

  void _restartAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    if (widget.offers.length < 2) return;

    _autoScrollTimer = Timer.periodic(_autoScrollInterval, (_) {
      if (!mounted || !_pageController.hasClients || widget.offers.isEmpty) {
        return;
      }
      final nextIndex = (_currentPage + 1) % widget.offers.length;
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
    final offers = widget.offers;
    if (offers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.availableAudiences.length > 1) ...[
          _AudienceTabsRow(
            audiences: widget.availableAudiences,
            selectedAudience: widget.selectedAudience,
            onSelect: widget.onSelectAudience,
          ),
          SizedBox(height: 10.h),
        ],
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
                itemCount: offers.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (_, index) {
                  final offer = offers[index];
                  return _OfferBannerCard(
                    key: ValueKey<String>(offer.id),
                    offer: offer,
                    backdropColor: _backdropColorFor(index),
                    isFavorite: widget.favoriteIds.contains(offer.id),
                    onBookNow: () => widget.onBookNow(offer),
                    onToggleFavorite: () => widget.onToggleFavorite(offer.id),
                  );
                },
              ),
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(offers.length, (index) {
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
    );
  }

  Color _backdropColorFor(int index) {
    const palette = <Color>[
      Color(0xFF3154B5),
      Color(0xFF234EE0),
      Color(0xFF142454),
      Color(0xFF1D43C2),
    ];
    return palette[index % palette.length];
  }
}

class _AudienceTabsRow extends StatelessWidget {
  const _AudienceTabsRow({
    required this.audiences,
    required this.selectedAudience,
    required this.onSelect,
  });

  final List<OfferAudience> audiences;
  final OfferAudience selectedAudience;
  final ValueChanged<OfferAudience> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: List.generate(audiences.length, (index) {
            final audience = audiences[index];
            final isSelected = audience == selectedAudience;

            return Padding(
              padding: EdgeInsets.only(
                right: index == audiences.length - 1 ? 0 : 8.w,
              ),
              child: Material(
                color: isSelected
                    ? AppColorConstants.espresso
                    : AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22.r),
                  onTap: () => onSelect(audience),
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
                        audience.label,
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

class _OfferBannerCard extends StatelessWidget {
  const _OfferBannerCard({
    super.key,
    required this.offer,
    required this.backdropColor,
    required this.isFavorite,
    required this.onBookNow,
    required this.onToggleFavorite,
  });

  final PromoOffer offer;
  final Color backdropColor;
  final bool isFavorite;
  final VoidCallback onBookNow;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final imagePath = offer.resolveImage();
    final promoCode = offer.promoCode.trim();
    final promoLabel = promoCode.isNotEmpty
        ? promoCode
        : offer.discountLabel.trim();

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(color: backdropColor)),
        _OfferBannerImage(imagePath: imagePath, backdropColor: backdropColor),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                backdropColor.withValues(alpha: 0.94),
                backdropColor.withValues(alpha: 0.72),
                backdropColor.withValues(alpha: 0.14),
                AppColorConstants.transparent,
              ],
              stops: const [0.0, 0.36, 0.66, 1.0],
            ),
          ),
        ),
        if (promoLabel.isNotEmpty)
          Positioned(
            top: 14.h,
            right: 16.w,
            child: _PromoCodeBadge(label: promoLabel, copyValue: promoCode),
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
                      offer.title,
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
                      offer.subtitle,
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
                    message: isFavorite ? 'Remove favorite' : 'Favorite offer',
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

class _PromoCodeBadge extends StatelessWidget {
  const _PromoCodeBadge({required this.label, required this.copyValue});

  final String label;
  final String copyValue;

  Future<void> _copy(BuildContext context) async {
    if (copyValue.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: copyValue));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Promo code copied')));
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.textPrimary.withValues(alpha: 0.62),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: copyValue.isEmpty ? null : () => _copy(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 140.w),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_offer_rounded,
                  size: 12.r,
                  color: AppColorConstants.secondaryContainer,
                ),
                SizedBox(width: 5.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3.sp,
                      color: AppColorConstants.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferBannerImage extends StatelessWidget {
  const _OfferBannerImage({
    required this.imagePath,
    required this.backdropColor,
  });

  final String? imagePath;
  final Color backdropColor;

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim() ?? '';
    if (path.isEmpty) return _fallbackGradient();

    Widget errorBuilder(BuildContext _, Object _, StackTrace? _) =>
        _fallbackGradient();

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        alignment: Alignment.centerRight,
        errorBuilder: errorBuilder,
      );
    }

    if (path.startsWith('data:image/')) {
      final commaIndex = path.indexOf(',');
      if (commaIndex > 0 && commaIndex + 1 < path.length) {
        try {
          final bytes = base64Decode(path.substring(commaIndex + 1));
          if (bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: errorBuilder,
            );
          }
        } catch (_) {
          // Fall through to the branded fallback below.
        }
      }
      return _fallbackGradient();
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
      errorBuilder: errorBuilder,
    );
  }

  Widget _fallbackGradient() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [backdropColor, AppColorConstants.espresso],
        ),
      ),
    );
  }
}
