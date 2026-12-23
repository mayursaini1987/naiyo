import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/home/presentation/views/widgets/home_banner_image.dart';

/// Editorial smartphone preview mockup showcasing NAIYO's live Consumer Home
/// layout, blue-and-white palette, and floating Chair Sync / privilege accents.
class LandingPhoneMockup extends StatefulWidget {
  const LandingPhoneMockup({super.key});

  @override
  State<LandingPhoneMockup> createState() => _LandingPhoneMockupState();
}

class _LandingPhoneMockupState extends State<LandingPhoneMockup>
    with SingleTickerProviderStateMixin {
  static const double _canvasWidth = 360;
  static const double _canvasHeight = 420;

  late final AnimationController _entranceController;
  late final Animation<double> _phoneOpacity;
  late final Animation<double> _phoneSlide;
  late final Animation<double> _accentReveal;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..forward();

    _phoneOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
    );
    _phoneSlide = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _accentReveal = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: _canvasWidth.r,
            height: _canvasHeight.r,
            child: AnimatedBuilder(
              animation: _entranceController,
              builder: (context, child) {
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Editorial mirror arch and scissor-cut ribbon behind device
                    Positioned.fill(
                      child: Opacity(
                        opacity: _phoneOpacity.value,
                        child: CustomPaint(
                          painter: _EditorialSalonBackdropPainter(),
                        ),
                      ),
                    ),
                    // Smartphone frame anchored to bottom so the landing sheet overlaps cleanly
                    Positioned(
                      top: 16.r,
                      bottom: -22.r,
                      child: Transform.translate(
                        offset: Offset(0, _phoneSlide.value.r),
                        child: Opacity(
                          opacity: _phoneOpacity.value,
                          child: const _PhoneDeviceFrame(),
                        ),
                      ),
                    ),
                    // NAIYO signature scissor mark riding the left ribbon
                    Positioned(
                      left: 12.r,
                      top: 158.r,
                      child: Transform.scale(
                        scale: _accentReveal.value.clamp(0.0, 1.1),
                        child: Transform.rotate(
                          angle: 0.36,
                          child: Container(
                            width: 34.r,
                            height: 34.r,
                            decoration: BoxDecoration(
                              color: AppColorConstants.cardSurface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColorConstants.dividerSand,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColorConstants.espresso.withValues(
                                    alpha: 0.09,
                                  ),
                                  blurRadius: 10.r,
                                  offset: Offset(0, 4.r),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.content_cut_rounded,
                              color: AppColorConstants.primary,
                              size: 18.r,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Upper-right floating privilege pill
                    Positioned(
                      right: 6.r,
                      top: 6.r,
                      child: Transform.scale(
                        scale: _accentReveal.value.clamp(0.0, 1.05),
                        alignment: Alignment.centerRight,
                        child: _FloatingFeaturePill(
                          width: 102.r,
                          height: 30.r,
                          backgroundColor: AppColorConstants.espresso,
                          borderColor: AppColorConstants.accent,
                          icon: Icons.auto_awesome_rounded,
                          iconColor: AppColorConstants.accent,
                          label: 'NAIYO15 · 4.9★',
                          textColor: AppColorConstants.creamBadge,
                        ),
                      ),
                    ),
                    // Lower-left floating Chair Sync badge over studio photo edge
                    Positioned(
                      left: 4.r,
                      top: 304.r,
                      child: Transform.scale(
                        scale: _accentReveal.value.clamp(0.0, 1.05),
                        alignment: Alignment.centerLeft,
                        child: _FloatingFeaturePill(
                          width: 106.r,
                          height: 30.r,
                          backgroundColor: AppColorConstants.cardSurface,
                          borderColor: AppColorConstants.dividerWarm,
                          icon: Icons.verified_rounded,
                          iconColor: AppColorConstants.verifiedGreen,
                          label: 'Chair Sync Live',
                          textColor: AppColorConstants.espresso,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingFeaturePill extends StatelessWidget {
  const _FloatingFeaturePill({
    required this.width,
    required this.height,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.textColor,
  });

  final double width;
  final double height;
  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: borderColor, width: 1.1.r),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.espresso.withValues(alpha: 0.12),
            blurRadius: 14.r,
            offset: Offset(0, 6.r),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.contain,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15.r, color: iconColor),
            SizedBox(width: 5.r),
            Text(
              label,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneDeviceFrame extends StatelessWidget {
  const _PhoneDeviceFrame();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 242.r,
      decoration: BoxDecoration(
        color: AppColorConstants.espresso,
        borderRadius: BorderRadius.circular(36.r),
        border: Border.all(color: AppColorConstants.dividerSand, width: 1.4.r),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.espresso.withValues(alpha: 0.2),
            blurRadius: 28.r,
            offset: Offset(0, 12.r),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(8.r, 8.r, 8.r, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        child: ColoredBox(
          color: AppColorConstants.surface,
          child: FittedBox(
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 390.r,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 10.r),
                  const _MockupStatusBar(),
                  SizedBox(height: 10.r),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18.r),
                    child: const _MockupHomeTopBar(),
                  ),
                  SizedBox(height: 12.r),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18.r),
                    child: const _MockupSearchRow(),
                  ),
                  SizedBox(height: 14.r),
                  const _MockupTreatmentShowcase(),
                  SizedBox(height: 14.r),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18.r),
                    child: const _MockupNearbyStudiosHeader(),
                  ),
                  SizedBox(height: 10.r),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.r, 0, 18.r, 16.r),
                    child: const _MockupStudioCard(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MockupStatusBar extends StatelessWidget {
  const _MockupStatusBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '9:41',
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          Container(
            width: 102.r,
            height: 26.r,
            decoration: BoxDecoration(
              color: AppColorConstants.espresso,
              borderRadius: BorderRadius.circular(16.r),
            ),
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 8.r),
            child: Container(
              width: 9.r,
              height: 9.r,
              decoration: const BoxDecoration(
                color: AppColorConstants.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.signal_cellular_alt,
                size: 16.r,
                color: AppColorConstants.textPrimary,
              ),
              SizedBox(width: 4.r),
              Icon(
                Icons.wifi,
                size: 16.r,
                color: AppColorConstants.textPrimary,
              ),
              SizedBox(width: 4.r),
              Icon(
                Icons.battery_full,
                size: 17.r,
                color: AppColorConstants.textPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockupHomeTopBar extends StatelessWidget {
  const _MockupHomeTopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.location_on_outlined,
          color: AppColorConstants.primary,
          size: 22.r,
        ),
        SizedBox(width: 8.r),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Location',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'SoHo, New York',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 2.r),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18.r,
                    color: AppColorConstants.textPrimary,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 10.r),
        _buildTopCircleIcon(Icons.card_giftcard_outlined),
        SizedBox(width: 8.r),
        _buildTopCircleIcon(Icons.workspace_premium_outlined),
      ],
    );
  }

  Widget _buildTopCircleIcon(IconData icon) {
    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColorConstants.border),
      ),
      child: Icon(icon, size: 19.r, color: AppColorConstants.textPrimary),
    );
  }
}

class _MockupSearchRow extends StatelessWidget {
  const _MockupSearchRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 46.r,
            padding: EdgeInsets.symmetric(horizontal: 14.r),
            decoration: BoxDecoration(
              color: AppColorConstants.cardSurface,
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(color: AppColorConstants.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 21.r,
                  color: AppColorConstants.primary,
                ),
                SizedBox(width: 8.r),
                Expanded(
                  child: Text(
                    'Search salons, fades, beard...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.r),
        Container(
          width: 46.r,
          height: 46.r,
          decoration: BoxDecoration(
            color: AppColorConstants.cardSurface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColorConstants.border),
          ),
          child: Icon(
            Icons.tune_rounded,
            size: 20.r,
            color: AppColorConstants.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _MockupTreatmentShowcase extends StatelessWidget {
  const _MockupTreatmentShowcase();

  static const List<String> _categories = [
    'Popular',
    'Skin Care',
    'Hair Care',
    'Treatments',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < _categories.length; i++) ...[
                  Container(
                    height: 36.r,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.r,
                      vertical: 8.r,
                    ),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? AppColorConstants.espresso
                          : AppColorConstants.cardSurface,
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(
                        color: i == 0
                            ? AppColorConstants.espresso
                            : AppColorConstants.dividerWarm,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _categories[i],
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: i == 0
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: i == 0
                              ? AppColorConstants.white
                              : AppColorConstants.espresso,
                        ),
                      ),
                    ),
                  ),
                  if (i < _categories.length - 1) SizedBox(width: 8.r),
                ],
              ],
            ),
          ),
          SizedBox(height: 12.r),
          ClipRRect(
            borderRadius: BorderRadius.circular(22.r),
            child: SizedBox(
              height: 176.r,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(color: AppColorConstants.primary),
                  ),
                  Image.asset(
                    'assets/images/home/treatment_acne.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                    errorBuilder: (_, _, _) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColorConstants.primary,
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
                          AppColorConstants.primary.withValues(alpha: 0.94),
                          AppColorConstants.primary.withValues(alpha: 0.72),
                          AppColorConstants.primary.withValues(alpha: 0.14),
                          AppColorConstants.transparent,
                        ],
                        stops: const [0.0, 0.36, 0.66, 1.0],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.r, 18.r, 18.r, 16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Acne\nTreatment',
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: AppColorConstants.white,
                          ),
                        ),
                        SizedBox(height: 6.r),
                        Text(
                          'Clear, calm &\nhealthy skin',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w400,
                            height: 1.32,
                            color: AppColorConstants.white.withValues(
                              alpha: 0.92,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 18.r,
                                vertical: 9.r,
                              ),
                              decoration: BoxDecoration(
                                color: AppColorConstants.creamBadge,
                                borderRadius: BorderRadius.circular(22.r),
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
                            SizedBox(width: 10.r),
                            Container(
                              width: 38.r,
                              height: 38.r,
                              decoration: BoxDecoration(
                                color: AppColorConstants.white.withValues(
                                  alpha: 0.22,
                                ),
                                borderRadius: BorderRadius.circular(13.r),
                                border: Border.all(
                                  color: AppColorConstants.white.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                              ),
                              child: Icon(
                                Icons.favorite_border_rounded,
                                size: 19.r,
                                color: AppColorConstants.white,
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
          ),
          SizedBox(height: 10.r),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final isActive = index == 0;
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 3.5.r),
                height: 5.r,
                width: isActive ? 18.r : 5.r,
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
      ),
    );
  }
}

class _MockupNearbyStudiosHeader extends StatelessWidget {
  const _MockupNearbyStudiosHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            'Nearby Studios',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
        SizedBox(width: 12.r),
        Text(
          '12 open now',
          style: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            color: AppColorConstants.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _MockupStudioCard extends StatelessWidget {
  const _MockupStudioCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 16.r,
            offset: Offset(0, 6.r),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
            child: SizedBox(
              height: 118.r,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HomeBannerImage(
                    imagePath: 'assets/images/home/studio_maison_noir.jpg',
                    height: 118.r,
                    borderRadius: BorderRadius.zero,
                    fallbackIcon: Icons.storefront_rounded,
                    fallbackLabel: 'Maison Noir Grooming',
                  ),
                  Positioned(
                    top: 10.r,
                    right: 12.r,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.r,
                        vertical: 4.r,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.textPrimary.withValues(
                          alpha: 0.68,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '1/4',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.white,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8.r,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        final isActive = index == 0;
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 3.r),
                          height: 5.r,
                          width: isActive ? 15.r : 5.r,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColorConstants.white
                                : AppColorConstants.white.withValues(
                                    alpha: 0.55,
                                  ),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(18.r, 12.r, 18.r, 14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.r,
                        vertical: 4.r,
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
                          SizedBox(width: 5.r),
                          Text(
                            'Verified Studio',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColorConstants.verifiedGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.r,
                        vertical: 4.r,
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
                            size: 14.r,
                            color: AppColorConstants.primary,
                          ),
                          SizedBox(width: 4.r),
                          Text(
                            '4.9',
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
                SizedBox(height: 8.r),
                Text(
                  'Maison Noir Grooming',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 3.r),
                Text(
                  '0.6 km away · 3 seats · 2 staff',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(height: 10.r),
                const Divider(height: 1, color: AppColorConstants.border),
                SizedBox(height: 10.r),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Avg haircut',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                          SizedBox(height: 2.r),
                          Text(
                            '₹38',
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.r,
                        vertical: 10.r,
                      ),
                      decoration: BoxDecoration(
                        color: AppColorConstants.primary,
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Text(
                        'Book Now',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.white,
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
    );
  }
}

class _EditorialSalonBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const logicalWidth = 360.0;
    const logicalHeight = 420.0;
    canvas.save();
    canvas.scale(size.width / logicalWidth, size.height / logicalHeight);

    // Soft blue ambient glows behind the phone stage
    canvas.drawCircle(
      const Offset(logicalWidth * 0.22, logicalHeight * 0.34),
      92,
      Paint()..color = AppColorConstants.sandBackground.withValues(alpha: 0.65),
    );
    canvas.drawCircle(
      const Offset(logicalWidth * 0.80, logicalHeight * 0.42),
      78,
      Paint()
        ..color = AppColorConstants.secondaryContainer.withValues(alpha: 0.72),
    );

    // Tall arched salon mirror silhouette inspired by Atelier Lumière & Maison Noir
    const archWidth = 282.0;
    const archLeft = (logicalWidth - archWidth) / 2;
    final archRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(archLeft, 6, archWidth, logicalHeight - 6),
      topLeft: const Radius.circular(141),
      topRight: const Radius.circular(141),
    );
    canvas.drawRRect(
      archRect,
      Paint()
        ..color = AppColorConstants.accent.withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Sweeping blue scissor-cut arc behind the phone
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          AppColorConstants.primary.withValues(alpha: 0.0),
          AppColorConstants.primary.withValues(alpha: 0.62),
          AppColorConstants.accent.withValues(alpha: 0.55),
          AppColorConstants.accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.25, 0.75, 1.0],
      ).createShader(const Rect.fromLTWH(0, 160, logicalWidth, 100))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final ribbonPath = Path()
      ..moveTo(4, 152)
      ..cubicTo(
        logicalWidth * 0.22,
        204,
        logicalWidth * 0.74,
        244,
        logicalWidth - 8,
        198,
      );
    canvas.drawPath(ribbonPath, ribbonPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
