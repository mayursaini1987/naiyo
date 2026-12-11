import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Scaled font sizes derived from [AppFontSizes] for the miniature phone preview.
abstract final class _MockupFontSizes {
  static const double _scale = 0.62;

  static const double status = AppFontSizes.bodyLarge * _scale;
  static const double caption = AppFontSizes.caption * 0.67;
  static const double body = AppFontSizes.body * _scale;
  static const double sectionTitle = AppFontSizes.title * _scale;
  static const double promoTitle = AppFontSizes.button * _scale;
  static const double promoHighlight = AppFontSizes.pageTitle * _scale;
  static const double pill = AppFontSizes.micro * 0.55;
  static const double footnote = AppFontSizes.micro * 0.46;
}

/// Decorative smartphone preview mockup with curved scissor-cut ribbon for [LandingView].
class LandingPhoneMockup extends StatelessWidget {
  const LandingPhoneMockup({super.key});

  static const double _canvasWidth = 340;
  static const double _canvasHeight = 410;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: _canvasWidth,
          height: _canvasHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Subtle behind-phone scissor arc tail on left & right
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScissorRibbonPainter(),
                ),
              ),
              // Smartphone device frame anchored to bottom so the white sheet overlaps it cleanly
              Positioned(
                top: 14,
                bottom: -24,
                child: _PhoneDeviceFrame(),
              ),
              // Foreground scissor & sweeping cut line across the phone mockup
              Positioned.fill(
                child: CustomPaint(
                  painter: _ForegroundCutArcPainter(),
                ),
              ),
              Positioned(
                left: 8,
                top: 162,
                child: Transform.rotate(
                  angle: 0.42,
                  child: const Icon(
                    Icons.content_cut_rounded,
                    color: AuthViewPalette.primaryCoral,
                    size: 28,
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

class _PhoneDeviceFrame extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: const Color(0xFF141416),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: const Color(0xFF3E3E44), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 0),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: ColoredBox(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const _MockupStatusBar(),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: _MockupLocationHeader(),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: _MockupSearchRow(),
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: _MockupSectionHeader(title: '#SpecialForYou'),
              ),
              const SizedBox(height: 8),
              const _MockupPromoCarousel(),
              const SizedBox(height: 7),
              const _MockupCarouselDots(),
              const SizedBox(height: 11),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: _MockupSectionHeader(title: 'Services'),
              ),
              const SizedBox(height: 9),
              const _MockupServicesRow(),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: _MockupSectionHeader(title: 'Top Rated Salons'),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F6F8),
                    borderRadius: BorderRadius.circular(8),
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

class _MockupStatusBar extends StatelessWidget {
  const _MockupStatusBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '9:41',
            style: TextStyle(
              fontSize: _MockupFontSizes.status,
              fontWeight: FontWeight.w700,
              color: Color(0xFF141416),
            ),
          ),
          Container(
            width: 62,
            height: 17,
            decoration: BoxDecoration(
              color: const Color(0xFF141416),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF2B3548),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_alt, size: 10, color: Color(0xFF141416)),
              SizedBox(width: 2),
              Icon(Icons.wifi, size: 10, color: Color(0xFF141416)),
              SizedBox(width: 2),
              Icon(Icons.battery_full, size: 11, color: Color(0xFF141416)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockupLocationHeader extends StatelessWidget {
  const _MockupLocationHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Location',
              style: TextStyle(
                fontSize: _MockupFontSizes.caption,
                color: Color(0xFF8C8C94),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  size: 11,
                  color: AuthViewPalette.primaryCoral,
                ),
                SizedBox(width: 2),
                Text(
                  'New York, USA',
                  style: TextStyle(
                    fontSize: _MockupFontSizes.status,
                    fontWeight: FontWeight.w600,
                    color: AuthViewPalette.textDark,
                  ),
                ),
                SizedBox(width: 1),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 12,
                  color: AuthViewPalette.textDark,
                ),
              ],
            ),
          ],
        ),
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFFF3F3F6),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications,
                size: 12,
                color: AuthViewPalette.textDark,
              ),
              Positioned(
                top: 5,
                right: 6,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AuthViewPalette.primaryCoral,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE9E9EE), width: 1),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.search,
                  size: 13,
                  color: AuthViewPalette.primaryCoral,
                ),
                SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Search Salon, Specialist...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: _MockupFontSizes.body,
                      color: Color(0xFF9E9EA6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 7),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AuthViewPalette.primaryCoral,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.tune,
            size: 13,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _MockupSectionHeader extends StatelessWidget {
  const _MockupSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: _MockupFontSizes.sectionTitle,
              fontWeight: FontWeight.w700,
              color: AuthViewPalette.textDark,
            ),
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'See All',
          style: TextStyle(
            fontSize: _MockupFontSizes.body,
            fontWeight: FontWeight.w500,
            color: AuthViewPalette.primaryCoral,
          ),
        ),
      ],
    );
  }
}

class _MockupPromoCarousel extends StatelessWidget {
  const _MockupPromoCarousel();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        children: [
          Container(
            width: 186,
            height: 92,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFF101114),
                  Color(0xFF1F2126),
                  Color(0xFF42464D),
                ],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Stack(
                children: [
                  // Subtle salon interior architectural lines on the right side
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 82,
                    child: CustomPaint(
                      painter: _SalonInteriorSilhouettePainter(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Limited time!',
                            style: TextStyle(
                              fontSize: _MockupFontSizes.pill,
                              fontWeight: FontWeight.w700,
                              color: AuthViewPalette.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Get Special Discount',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: _MockupFontSizes.promoTitle,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              'Up to ',
                              style: TextStyle(
                                fontSize: _MockupFontSizes.caption,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              '40',
                              style: TextStyle(
                                fontSize: _MockupFontSizes.promoHighlight,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                            Text(
                              '%',
                              style: TextStyle(
                                fontSize: _MockupFontSizes.status,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'All Salons available | T&C Applied',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: _MockupFontSizes.footnote,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AuthViewPalette.primaryCoral,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Claim',
                                style: TextStyle(
                                  fontSize: _MockupFontSizes.pill,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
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
          ),
          const SizedBox(width: 8),
          Container(
            width: 80,
            height: 92,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: const Color(0xFF15171A),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Ge',
                  style: TextStyle(
                    fontSize: _MockupFontSizes.promoTitle,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Up',
                  style: TextStyle(
                    fontSize: _MockupFontSizes.caption,
                    color: Colors.white70,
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

class _MockupCarouselDots extends StatelessWidget {
  const _MockupCarouselDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 4; i++) ...[
          Container(
            width: 4.5,
            height: 4.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == 0
                  ? AuthViewPalette.primaryCoral
                  : const Color(0xFFDCDCE2),
            ),
          ),
          if (i < 3) const SizedBox(width: 4),
        ],
      ],
    );
  }
}

class _MockupServicesRow extends StatelessWidget {
  const _MockupServicesRow();

  @override
  Widget build(BuildContext context) {
    const items = [
      (label: 'Haircuts', icon: Icons.content_cut),
      (label: 'Make Up', icon: Icons.brush_rounded),
      (label: 'Shaving', icon: Icons.electric_bolt_rounded),
      (label: 'Massage', icon: Icons.spa_rounded),
      (label: 'Hair Spa', icon: Icons.face_retouching_natural),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDECEC),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    items[i].icon,
                    size: 18,
                    color: i.isEven
                        ? const Color(0xFF332018)
                        : AuthViewPalette.primaryCoral,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  items[i].label,
                  style: const TextStyle(
                    fontSize: _MockupFontSizes.caption,
                    fontWeight: FontWeight.w500,
                    color: AuthViewPalette.textDark,
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const SizedBox(width: 11),
          ],
        ],
      ),
    );
  }
}

class _SalonInteriorSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glassPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    final framePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Stylized salon mirror grid & shelves
    final mirrorRect = Rect.fromLTWH(size.width * 0.28, 8, size.width * 0.52, size.height - 18);
    canvas.drawRect(mirrorRect, glassPaint);
    canvas.drawRect(mirrorRect, framePaint);
    canvas.drawLine(
      Offset(mirrorRect.center.dx, mirrorRect.top),
      Offset(mirrorRect.center.dx, mirrorRect.bottom),
      framePaint,
    );
    canvas.drawLine(
      Offset(mirrorRect.left, mirrorRect.top + mirrorRect.height * 0.35),
      Offset(mirrorRect.right, mirrorRect.top + mirrorRect.height * 0.35),
      framePaint,
    );
    canvas.drawLine(
      Offset(mirrorRect.left, mirrorRect.top + mirrorRect.height * 0.7),
      Offset(mirrorRect.right, mirrorRect.top + mirrorRect.height * 0.7),
      framePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScissorRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Upper-left faint spiral trail behind the scissors
    final tailPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AuthViewPalette.primaryCoral.withValues(alpha: 0.0),
          AuthViewPalette.primaryCoral.withValues(alpha: 0.38),
        ],
      ).createShader(Rect.fromLTWH(0, 120, 70, 70))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final tailPath = Path()
      ..moveTo(4, 145)
      ..quadraticBezierTo(16, 134, 24, 168);
    canvas.drawPath(tailPath, tailPaint);

    // Right-side emerging curved tail behind/beyond the right bezel
    final rightTailPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.topRight,
        colors: [
          AuthViewPalette.primaryCoral.withValues(alpha: 0.45),
          AuthViewPalette.primaryCoral.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(size.width - 70, 195, 70, 60))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final rightPath = Path()
      ..moveTo(size.width - 52, 232)
      ..quadraticBezierTo(size.width - 10, 224, size.width - 6, 198);
    canvas.drawPath(rightPath, rightTailPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ForegroundCutArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final arcPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          AuthViewPalette.primaryCoral.withValues(alpha: 0.85),
          AuthViewPalette.primaryCoral.withValues(alpha: 0.55),
          AuthViewPalette.primaryCoral.withValues(alpha: 0.25),
        ],
      ).createShader(Rect.fromLTWH(28, 175, size.width - 70, 70))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(32, 182)
      ..cubicTo(
        size.width * 0.28,
        214,
        size.width * 0.65,
        242,
        size.width - 46,
        232,
      );

    // Draw softly along the sweeping cut curve
    final metric = path.computeMetrics().first;
    final visible = metric.extractPath(0, math.max(0, metric.length));
    canvas.drawPath(visible, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
