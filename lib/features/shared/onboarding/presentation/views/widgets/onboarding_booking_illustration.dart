import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Vector illustration for Slide 2 ("Effortless Appointments Bookings").
class OnboardingBookingIllustration extends StatelessWidget {
  const OnboardingBookingIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 320.r,
        height: 250.r,
        child: CustomPaint(
          painter: _BookingIllustrationPainter(),
        ),
      ),
    );
  }
}

class _BookingIllustrationPainter extends CustomPainter {
  static const Color _coral = AuthViewPalette.primaryCoral;
  static const Color _coralLight = Color(0xFFF38A84);
  static const Color _charcoal = Color(0xFF202124);
  static const Color _charcoalSoft = Color(0xFF3E4046);
  static const Color _skin = Color(0xFFF3BA9B);
  static const Color _skinShadow = Color(0xFFE09F7E);
  static const Color _bgShape = Color(0xFFEFEFF2);
  static const Color _lineGrey = Color(0xFFE2E2E7);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320.0, size.height / 250.0);
    const logicalSize = Size(320, 250);
    _drawBackdropShapes(canvas);
    _drawPhoneMockup(canvas);
    _drawPottedPlant(canvas);
    _drawPerson(canvas);
    _drawGroundLine(canvas, logicalSize);
    canvas.restore();
  }

  void _drawBackdropShapes(Canvas canvas) {
    final fill = Paint()..color = _bgShape;

    // Angled envelope shape top-left
    canvas.save();
    canvas.translate(58, 56);
    canvas.rotate(-0.34);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -15, 48, 30),
        const Radius.circular(3),
      ),
      fill,
    );
    final flapPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawLine(const Offset(-22, -13), const Offset(0, 3), flapPaint);
    canvas.drawLine(const Offset(22, -13), const Offset(0, 3), flapPaint);
    canvas.restore();

    // Faint person silhouette badge mid-left
    canvas.drawCircle(const Offset(50, 114), 8, fill);
    canvas.drawPath(
      Path()
        ..moveTo(35, 138)
        ..quadraticBezierTo(50, 124, 65, 138)
        ..close(),
      fill,
    );

    // Floating angled cards on top-right & mid-right
    canvas.save();
    canvas.translate(232, 56);
    canvas.rotate(0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-32, -20, 64, 40),
        const Radius.circular(4),
      ),
      fill,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(254, 108);
    canvas.rotate(0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -14, 44, 28),
        const Radius.circular(3),
      ),
      fill,
    );
    canvas.restore();

    // Faint potted silhouette behind right side
    canvas.drawRect(const Rect.fromLTWH(238, 190, 22, 24), fill);
    canvas.drawOval(const Rect.fromLTWH(228, 166, 20, 12), fill);
    canvas.drawOval(const Rect.fromLTWH(246, 162, 18, 12), fill);
  }

  void _drawPhoneMockup(Canvas canvas) {
    final bezelPaint = Paint()..color = _charcoal;
    final screenPaint = Paint()..color = Colors.white;
    final borderPaint = Paint()
      ..color = const Color(0xFFDCDCE2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Outer phone frame
    final outerRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(80, 34, 108, 180),
      const Radius.circular(14),
    );
    canvas.drawRRect(outerRect, bezelPaint);

    // White inner screen
    final screenRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(84, 38, 100, 172),
      const Radius.circular(11),
    );
    canvas.drawRRect(screenRect, screenPaint);

    // Top notch
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(116, 38, 36, 7),
        const Radius.circular(4),
      ),
      bezelPaint,
    );

    // Subtle header icons inside phone
    final headerLine = Paint()
      ..color = _lineGrey
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(93, 55), const Offset(102, 55), headerLine);
    canvas.drawLine(const Offset(93, 58), const Offset(100, 58), headerLine);
    canvas.drawCircle(const Offset(172, 56), 3, Paint()..color = _lineGrey);

    // Appointment list rows
    const rowY = [76.0, 108.0, 140.0, 172.0, 198.0];
    for (var i = 0; i < rowY.length; i++) {
      final y = rowY[i];
      final isCoral = i == 0 || i == 2;
      final dotColor = i == 4
          ? _lineGrey
          : (isCoral ? _coral : _charcoalSoft);

      canvas.drawCircle(Offset(99, y), 7, Paint()..color = dotColor);

      // Placeholder lines next to dot
      canvas.drawLine(
        Offset(113, y - 3),
        Offset(152, y - 3),
        Paint()
          ..color = const Color(0xFFD0D1D6)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(113, y + 3),
        Offset(140, y + 3),
        Paint()
          ..color = _lineGrey
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );

      // Divider line
      if (i < rowY.length - 1) {
        canvas.drawLine(
          Offset(90, y + 16),
          Offset(178, y + 16),
          Paint()
            ..color = const Color(0xFFF1F1F4)
            ..strokeWidth = 1.0,
        );
      }

      // Small status dot on the right
      if (i < 3) {
        canvas.drawCircle(
          Offset(170, y),
          3.2,
          Paint()..color = i == 0 ? _coral : _lineGrey,
        );
      }
    }

    canvas.drawRRect(screenRect, borderPaint);
  }

  void _drawPottedPlant(Canvas canvas) {
    // Terracotta coral pot bottom-left
    final potPath = Path()
      ..moveTo(46, 188)
      ..lineTo(72, 188)
      ..lineTo(68, 214)
      ..lineTo(50, 214)
      ..close();
    canvas.drawPath(potPath, Paint()..color = _coral);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 184, 30, 5),
        const Radius.circular(2),
      ),
      Paint()..color = _coralLight,
    );

    // Dark stems & leaves
    final stemPaint = Paint()
      ..color = _charcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(59, 184), const Offset(59, 152), stemPaint);
    canvas.drawLine(const Offset(57, 184), const Offset(48, 162), stemPaint);
    canvas.drawLine(const Offset(61, 184), const Offset(70, 162), stemPaint);

    final leafPaint = Paint()..color = _charcoal;
    const leaves = [
      (x: 59.0, y: 149.0, angle: 0.0),
      (x: 52.0, y: 158.0, angle: -0.6),
      (x: 66.0, y: 158.0, angle: 0.6),
      (x: 47.0, y: 168.0, angle: -0.8),
      (x: 71.0, y: 168.0, angle: 0.8),
      (x: 52.0, y: 176.0, angle: -0.7),
      (x: 66.0, y: 176.0, angle: 0.7),
    ];
    for (final leaf in leaves) {
      canvas.save();
      canvas.translate(leaf.x, leaf.y);
      canvas.rotate(leaf.angle);
      canvas.drawOval(const Rect.fromLTWH(-3, -6, 6, 11), leafPaint);
      canvas.restore();
    }
  }

  void _drawPerson(Canvas canvas) {
    final skinPaint = Paint()..color = _skin;
    final skinShadow = Paint()..color = _skinShadow;
    final hairPaint = Paint()..color = _charcoal;
    final shirtPaint = Paint()..color = _coral;
    final stripePaint = Paint()
      ..color = _coralLight
      ..strokeWidth = 1.8;

    // Hair bun at back
    canvas.drawCircle(const Offset(214, 70), 9, hairPaint);

    // Neck
    canvas.drawRect(const Rect.fromLTWH(189, 86, 16, 18), skinShadow);

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(181, 56, 30, 34),
        const Radius.circular(14),
      ),
      skinPaint,
    );

    // Hair top & side waves
    final hair = Path()
      ..moveTo(180, 72)
      ..quadraticBezierTo(180, 51, 197, 51)
      ..quadraticBezierTo(213, 52, 212, 72)
      ..quadraticBezierTo(205, 62, 193, 64)
      ..quadraticBezierTo(186, 66, 182, 76)
      ..close();
    canvas.drawPath(hair, hairPaint);
    canvas.drawCircle(const Offset(211, 73), 4, skinPaint);

    // Facial features
    canvas.drawCircle(const Offset(189, 71), 1.3, hairPaint);
    canvas.drawCircle(const Offset(199, 71), 1.3, hairPaint);
    canvas.drawArc(
      const Rect.fromLTWH(190, 78, 7, 4),
      0.1,
      math.pi - 0.2,
      false,
      Paint()
        ..color = _charcoal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );

    // Coral striped t-shirt torso
    final torso = Path()
      ..moveTo(170, 114)
      ..quadraticBezierTo(178, 100, 198, 100)
      ..quadraticBezierTo(222, 100, 232, 124)
      ..lineTo(234, 214)
      ..lineTo(172, 214)
      ..close();
    canvas.drawPath(torso, shirtPaint);

    // Horizontal shirt stripes clipped inside torso
    canvas.save();
    canvas.clipPath(torso);
    for (var y = 114.0; y <= 206.0; y += 13.0) {
      canvas.drawLine(Offset(166, y), Offset(238, y), stripePaint);
    }
    canvas.restore();

    // Left arm reaching forward holding phone
    final arm = Path()
      ..moveTo(210, 122)
      ..lineTo(214, 154)
      ..lineTo(156, 152)
      ..lineTo(156, 142)
      ..lineTo(198, 142)
      ..lineTo(196, 120)
      ..close();
    canvas.drawPath(arm, skinPaint);

    // Small dark phone in hand
    canvas.save();
    canvas.translate(148, 144);
    canvas.rotate(0.28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -4, 22, 7),
        const Radius.circular(2),
      ),
      Paint()..color = _charcoal,
    );
    canvas.restore();

    // Hand
    canvas.drawCircle(const Offset(157, 147), 6.5, skinPaint);
  }

  void _drawGroundLine(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(28, size.height - 36),
      Offset(size.width - 28, size.height - 36),
      Paint()
        ..color = _charcoal
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
