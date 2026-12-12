import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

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
          child: FittedBox(
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 390,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 14),
                  const _MockupStatusBar(),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _MockupLocationHeader(),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _MockupSearchRow(),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _MockupSectionHeader(title: '#SpecialForYou'),
                  ),
                  const SizedBox(height: 14),
                  const _MockupPromoCarousel(),
                  const SizedBox(height: 12),
                  const _MockupCarouselDots(),
                  const SizedBox(height: 18),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _MockupSectionHeader(title: 'Services'),
                  ),
                  const SizedBox(height: 15),
                  const _MockupServicesRow(),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: _MockupSectionHeader(title: 'Top Rated Salons'),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F6F8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '9:41',
            style: TextStyle(
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.w700,
              color: Color(0xFF141416),
            ),
          ),
          Container(
            width: 105,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF141416),
              borderRadius: BorderRadius.circular(17),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Color(0xFF2B3548),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_alt, size: 17, color: Color(0xFF141416)),
              SizedBox(width: 4),
              Icon(Icons.wifi, size: 17, color: Color(0xFF141416)),
              SizedBox(width: 4),
              Icon(Icons.battery_full, size: 18, color: Color(0xFF141416)),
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
                fontSize: AppFontSizes.caption,
                color: Color(0xFF8C8C94),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  size: 18,
                  color: AuthViewPalette.primaryCoral,
                ),
                SizedBox(width: 4),
                Text(
                  'New York, USA',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w600,
                    color: AuthViewPalette.textDark,
                  ),
                ),
                SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 20,
                  color: AuthViewPalette.textDark,
                ),
              ],
            ),
          ],
        ),
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFFF3F3F6),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications,
                size: 20,
                color: AuthViewPalette.textDark,
              ),
              Positioned(
                top: 8,
                right: 10,
                child: Container(
                  width: 7,
                  height: 7,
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
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE9E9EE), width: 1.5),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.search,
                  size: 22,
                  color: AuthViewPalette.primaryCoral,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search Salon, Specialist...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: Color(0xFF9E9EA6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AuthViewPalette.primaryCoral,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.tune,
            size: 22,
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
              fontSize: AppFontSizes.heading,
              fontWeight: FontWeight.w700,
              color: AuthViewPalette.textDark,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'See All',
          style: TextStyle(
            fontSize: AppFontSizes.body,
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
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          Container(
            width: 315,
            height: 156,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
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
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // Subtle salon interior architectural lines on the right side
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 138,
                    child: CustomPaint(
                      painter: _SalonInteriorSilhouettePainter(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'Limited time!',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption,
                              fontWeight: FontWeight.w700,
                              color: AuthViewPalette.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Get Special Discount',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSizes.body,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              'Up to ',
                              style: TextStyle(
                                fontSize: AppFontSizes.caption,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              '40',
                              style: TextStyle(
                                fontSize: AppFontSizes.heading,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                            Text(
                              '%',
                              style: TextStyle(
                                fontSize: AppFontSizes.body,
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
                                  fontSize: AppFontSizes.caption,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AuthViewPalette.primaryCoral,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text(
                                'Claim',
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption,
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
          const SizedBox(width: 14),
          Container(
            width: 135,
            height: 156,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color(0xFF15171A),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Ge',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Up',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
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
            width: 7.5,
            height: 7.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == 0
                  ? AuthViewPalette.primaryCoral
                  : const Color(0xFFDCDCE2),
            ),
          ),
          if (i < 3) const SizedBox(width: 7),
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
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDECEC),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    items[i].icon,
                    size: 30,
                    color: i.isEven
                        ? const Color(0xFF332018)
                        : AuthViewPalette.primaryCoral,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  items[i].label,
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w500,
                    color: AuthViewPalette.textDark,
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const SizedBox(width: 18),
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
      ..strokeWidth = 1.6;

    // Stylized salon mirror grid & shelves
    final mirrorRect = Rect.fromLTWH(size.width * 0.28, 14, size.width * 0.52, size.height - 30);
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
