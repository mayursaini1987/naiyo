import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Vector illustration matching the "What is Your Location?" screen artwork.
class LocationAccessIllustration extends StatelessWidget {
  const LocationAccessIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 300.r,
        height: 240.r,
        child: CustomPaint(
          painter: _LocationAccessIllustrationPainter(),
        ),
      ),
    );
  }
}

class _LocationAccessIllustrationPainter extends CustomPainter {
  static const Color _coral = AuthViewPalette.primaryCoral;
  static const Color _coralDark = Color(0xFFC94B45);
  static const Color _charcoal = Color(0xFF202124);
  static const Color _shirtGrey = Color(0xFF6B6E75);
  static const Color _skin = Color(0xFFF3BA9B);
  static const Color _skinShadow = Color(0xFFE09F7E);
  static const Color _skyline = Color(0xFFEBECEF);
  static const Color _skylineWindow = Color(0xFFF7F8FA);
  static const Color _mapLight = Color(0xFFF2F3F5);
  static const Color _mapMid = Color(0xFFDADCE0);
  static const Color _mapDark = Color(0xFF6E7178);
  static const Color _mapDeep = Color(0xFF4E5158);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300.0, size.height / 240.0);
    _drawCitySkyline(canvas);
    _drawSidePins(canvas);
    _drawFoldedMap(canvas);
    _drawMainPin(canvas);
    canvas.restore();
  }

  void _drawCitySkyline(Canvas canvas) {
    final buildingPaint = Paint()..color = _skyline;
    final windowPaint = Paint()..color = _skylineWindow;

    // Subtle cloud outline above skyline
    final cloudPaint = Paint()
      ..color = _skyline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final cloud = Path()
      ..moveTo(148, 42)
      ..lineTo(186, 42)
      ..arcToPoint(
        const Offset(180, 32),
        radius: const Radius.circular(6),
        clockwise: false,
      )
      ..arcToPoint(
        const Offset(164, 28),
        radius: const Radius.circular(9),
        clockwise: false,
      )
      ..arcToPoint(
        const Offset(152, 34),
        radius: const Radius.circular(7),
        clockwise: false,
      )
      ..arcToPoint(
        const Offset(148, 42),
        radius: const Radius.circular(5),
        clockwise: false,
      );
    canvas.drawPath(cloud, cloudPaint);

    // Left skyline silhouettes
    canvas.drawRect(const Rect.fromLTWH(56, 72, 28, 72), buildingPaint);
    canvas.drawRect(const Rect.fromLTWH(88, 52, 26, 92), buildingPaint);
    canvas.drawRect(const Rect.fromLTWH(116, 86, 22, 58), buildingPaint);

    // Right skyline silhouettes
    canvas.drawRect(const Rect.fromLTWH(168, 76, 24, 68), buildingPaint);
    canvas.drawRect(const Rect.fromLTWH(196, 62, 28, 82), buildingPaint);
    canvas.drawRect(const Rect.fromLTWH(228, 92, 22, 52), buildingPaint);

    // Subtle windows on left and right buildings
    for (var row = 0; row < 4; row++) {
      final y = 60.0 + row * 12.0;
      canvas.drawRect(Rect.fromLTWH(94, y, 5, 6), windowPaint);
      canvas.drawRect(Rect.fromLTWH(103, y, 5, 6), windowPaint);
    }
    for (var row = 0; row < 3; row++) {
      final y = 72.0 + row * 12.0;
      canvas.drawRect(Rect.fromLTWH(202, y, 5, 6), windowPaint);
      canvas.drawRect(Rect.fromLTWH(212, y, 5, 6), windowPaint);
    }
  }

  void _drawSidePins(Canvas canvas) {
    _drawMiniPin(canvas, const Offset(58, 126), 13);
    _drawMiniPin(canvas, const Offset(240, 118), 11);
  }

  void _drawMiniPin(Canvas canvas, Offset tip, double radius) {
    final pinPaint = Paint()..color = _coral;
    final center = Offset(tip.dx, tip.dy - radius * 1.45);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        center.dx - radius * 1.05,
        center.dy + radius * 0.5,
        center.dx - radius,
        center.dy,
      )
      ..arcToPoint(
        Offset(center.dx + radius, center.dy),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..quadraticBezierTo(
        center.dx + radius * 1.05,
        center.dy + radius * 0.5,
        tip.dx,
        tip.dy,
      )
      ..close();
    canvas.drawPath(path, pinPaint);
    canvas.drawCircle(center, radius * 0.38, Paint()..color = Colors.white);
  }

  void _drawFoldedMap(Canvas canvas) {
    final borderPaint = Paint()
      ..color = const Color(0xFF9EA2AA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;

    // 3-panel folded perspective map
    final leftPanel = Path()
      ..moveTo(48, 150)
      ..lineTo(116, 138)
      ..lineTo(106, 214)
      ..lineTo(28, 222)
      ..close();
    final midPanel = Path()
      ..moveTo(116, 138)
      ..lineTo(192, 146)
      ..lineTo(196, 222)
      ..lineTo(106, 214)
      ..close();
    final rightPanel = Path()
      ..moveTo(192, 146)
      ..lineTo(256, 138)
      ..lineTo(276, 214)
      ..lineTo(196, 222)
      ..close();

    // Base fill
    canvas.drawPath(leftPanel, Paint()..color = _mapLight);
    canvas.drawPath(midPanel, Paint()..color = const Color(0xFFE7E8EC));
    canvas.drawPath(rightPanel, Paint()..color = _mapLight);

    // Left panel map blocks & roads
    canvas.save();
    canvas.clipPath(leftPanel);
    canvas.drawPath(
      Path()
        ..moveTo(46, 158)
        ..lineTo(80, 154)
        ..lineTo(74, 184)
        ..lineTo(40, 188)
        ..close(),
      Paint()..color = _mapMid,
    );
    canvas.drawPath(
      Path()
        ..moveTo(84, 166)
        ..lineTo(114, 162)
        ..lineTo(108, 198)
        ..lineTo(78, 202)
        ..close(),
      Paint()..color = _mapDark,
    );
    canvas.drawPath(
      Path()
        ..moveTo(34, 192)
        ..lineTo(72, 188)
        ..lineTo(66, 218)
        ..lineTo(28, 222)
        ..close(),
      Paint()..color = _mapDeep,
    );
    _drawMapRoads(canvas, [
      (const Offset(32, 188), const Offset(116, 178)),
      (const Offset(78, 142), const Offset(68, 222)),
    ]);
    canvas.restore();

    // Middle panel map blocks & roads
    canvas.save();
    canvas.clipPath(midPanel);
    canvas.drawPath(
      Path()
        ..moveTo(116, 166)
        ..lineTo(156, 170)
        ..lineTo(152, 204)
        ..lineTo(110, 198)
        ..close(),
      Paint()..color = _mapMid,
    );
    canvas.drawPath(
      Path()
        ..moveTo(158, 176)
        ..lineTo(194, 180)
        ..lineTo(196, 220)
        ..lineTo(154, 214)
        ..close(),
      Paint()..color = _mapDark,
    );
    _drawMapRoads(canvas, [
      (const Offset(108, 182), const Offset(198, 192)),
      (const Offset(154, 142), const Offset(148, 224)),
    ]);
    canvas.restore();

    // Right panel map blocks & roads
    canvas.save();
    canvas.clipPath(rightPanel);
    canvas.drawPath(
      Path()
        ..moveTo(194, 152)
        ..lineTo(228, 148)
        ..lineTo(234, 178)
        ..lineTo(196, 182)
        ..close(),
      Paint()..color = _mapMid,
    );
    canvas.drawPath(
      Path()
        ..moveTo(230, 158)
        ..lineTo(262, 154)
        ..lineTo(270, 188)
        ..lineTo(236, 192)
        ..close(),
      Paint()..color = _mapDark,
    );
    canvas.drawPath(
      Path()
        ..moveTo(198, 188)
        ..lineTo(240, 184)
        ..lineTo(246, 216)
        ..lineTo(200, 220)
        ..close(),
      Paint()..color = _mapDeep,
    );
    _drawMapRoads(canvas, [
      (const Offset(190, 184), const Offset(272, 176)),
      (const Offset(230, 140), const Offset(240, 222)),
    ]);
    canvas.restore();

    // Crisp outer fold borders
    canvas.drawPath(leftPanel, borderPaint);
    canvas.drawPath(midPanel, borderPaint);
    canvas.drawPath(rightPanel, borderPaint);
  }

  void _drawMapRoads(Canvas canvas, List<(Offset, Offset)> roads) {
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    for (final road in roads) {
      canvas.drawLine(road.$1, road.$2, roadPaint);
    }
  }

  void _drawMainPin(Canvas canvas) {
    const center = Offset(150, 96);
    const outerRadius = 46.0;
    const tip = Offset(150, 182);

    // Subtle ground shadow ellipse where pin touches map
    canvas.drawOval(
      const Rect.fromLTWH(130, 178, 40, 9),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // Pin body
    final pinPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        center.dx - outerRadius * 1.08,
        center.dy + outerRadius * 0.56,
        center.dx - outerRadius,
        center.dy,
      )
      ..arcToPoint(
        Offset(center.dx + outerRadius, center.dy),
        radius: const Radius.circular(outerRadius),
        clockwise: true,
      )
      ..quadraticBezierTo(
        center.dx + outerRadius * 1.08,
        center.dy + outerRadius * 0.56,
        tip.dx,
        tip.dy,
      )
      ..close();

    canvas.drawPath(pinPath, Paint()..color = _coral);
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = _coralDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // White circular portrait cutout
    const innerRadius = 33.0;
    canvas.drawCircle(center, innerRadius, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..color = _coralDark.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Person inside circular cutout
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: center, radius: innerRadius)),
    );
    _drawPersonInsidePin(canvas, center);
    canvas.restore();

    // Floating white "CURRENT LOCATION" label pill across bottom of pin
    final badgeRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(106, 134, 88, 28),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      badgeRect.shift(const Offset(0, 2)),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );
    canvas.drawRRect(badgeRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = const Color(0xFFE5E6EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'CURRENT LOCATION',
        style: TextStyle(
          color: _charcoal,
          fontSize: AppFontSizes.caption,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 142);
    canvas.save();
    canvas.translate(150, 141);
    canvas.scale(0.56);
    textPainter.paint(canvas, Offset(-textPainter.width / 2, 0));
    canvas.restore();

    // Subtle secondary line below label
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(126, 152, 48, 3),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFFD6D8DE),
    );
  }

  void _drawPersonInsidePin(Canvas canvas, Offset center) {
    final skinPaint = Paint()..color = _skin;
    final skinShadow = Paint()..color = _skinShadow;
    final hairPaint = Paint()..color = _charcoal;
    final shirtPaint = Paint()..color = _shirtGrey;

    // Back wavy hair volume
    final backHair = Path()
      ..moveTo(center.dx - 16, center.dy - 14)
      ..quadraticBezierTo(center.dx - 22, center.dy - 28, center.dx, center.dy - 30)
      ..quadraticBezierTo(center.dx + 22, center.dy - 28, center.dx + 20, center.dy - 10)
      ..quadraticBezierTo(center.dx + 24, center.dy - 2, center.dx + 14, center.dy + 4)
      ..lineTo(center.dx - 14, center.dy + 4)
      ..quadraticBezierTo(center.dx - 20, center.dy - 4, center.dx - 16, center.dy - 14)
      ..close();
    canvas.drawPath(backHair, hairPaint);

    // Grey t-shirt torso
    final torso = Path()
      ..moveTo(center.dx - 20, center.dy + 12)
      ..quadraticBezierTo(center.dx - 14, center.dy + 2, center.dx, center.dy + 2)
      ..quadraticBezierTo(center.dx + 18, center.dy + 2, center.dx + 24, center.dy + 16)
      ..lineTo(center.dx + 26, center.dy + 38)
      ..lineTo(center.dx - 22, center.dy + 38)
      ..close();
    canvas.drawPath(torso, shirtPaint);

    // Neck
    canvas.drawRect(
      Rect.fromLTWH(center.dx - 5, center.dy - 8, 10, 12),
      skinShadow,
    );

    // Face
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 10, center.dy - 24, 20, 21),
        const Radius.circular(9),
      ),
      skinPaint,
    );

    // Front hair fringe
    final frontHair = Path()
      ..moveTo(center.dx - 11, center.dy - 15)
      ..quadraticBezierTo(center.dx - 10, center.dy - 26, center.dx + 2, center.dy - 26)
      ..quadraticBezierTo(center.dx + 12, center.dy - 25, center.dx + 12, center.dy - 13)
      ..quadraticBezierTo(center.dx + 5, center.dy - 20, center.dx - 4, center.dy - 19)
      ..close();
    canvas.drawPath(frontHair, hairPaint);

    // Subtle facial features
    canvas.drawCircle(Offset(center.dx - 4, center.dy - 14), 1.0, hairPaint);
    canvas.drawCircle(Offset(center.dx + 4, center.dy - 14), 1.0, hairPaint);
    canvas.drawLine(
      Offset(center.dx - 1.5, center.dy - 9),
      Offset(center.dx + 2.5, center.dy - 9),
      Paint()
        ..color = _charcoal
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );

    // Waving arm on the left side of the portrait
    final arm = Path()
      ..moveTo(center.dx - 18, center.dy + 22)
      ..lineTo(center.dx - 25, center.dy + 2)
      ..lineTo(center.dx - 19, center.dy)
      ..lineTo(center.dx - 11, center.dy + 16)
      ..close();
    canvas.drawPath(arm, skinPaint);
    canvas.drawCircle(Offset(center.dx - 23, center.dy - 1), 4.5, skinPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
