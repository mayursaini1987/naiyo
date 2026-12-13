import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Vector illustration of two salon stylists matching the onboarding Slide 1 artwork.
class OnboardingStylistsIllustration extends StatelessWidget {
  const OnboardingStylistsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 320.r,
        height: 250.r,
        child: CustomPaint(
          painter: _StylistsIllustrationPainter(),
        ),
      ),
    );
  }
}

class _StylistsIllustrationPainter extends CustomPainter {
  static const Color _coral = AuthViewPalette.primaryCoral;
  static const Color _apronPocket = Color(0xFF932724);
  static const Color _charcoal = Color(0xFF202124);
  static const Color _charcoalSoft = Color(0xFF34363C);
  static const Color _skin = Color(0xFFF3BA9B);
  static const Color _skinShadow = Color(0xFFE09F7E);
  static const Color _faintGrey = Color(0xFFDCDDE2);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320.0, size.height / 250.0);
    const logicalSize = Size(320, 250);
    _drawBackgroundTools(canvas);
    _drawMaleBarber(canvas);
    _drawFemaleStylist(canvas);
    _drawGroundShadow(canvas, logicalSize);
    canvas.restore();
  }

  void _drawBackgroundTools(Canvas canvas) {
    final faintStroke = Paint()
      ..color = _faintGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Floating angled comb on the left
    canvas.save();
    canvas.translate(34, 114);
    canvas.rotate(-0.72);
    final combRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -5, 36, 10),
      const Radius.circular(3),
    );
    canvas.drawRRect(combRect, faintStroke);
    for (var x = -14.0; x <= 14.0; x += 4.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, 5), faintStroke);
    }
    canvas.restore();

    // Floating faint scissors on the right
    canvas.save();
    canvas.translate(274, 86);
    canvas.rotate(0.45);
    canvas.drawCircle(const Offset(-6, 12), 4.5, faintStroke);
    canvas.drawCircle(const Offset(6, 12), 4.5, faintStroke);
    canvas.drawLine(const Offset(-4, 8), const Offset(5, -14), faintStroke);
    canvas.drawLine(const Offset(4, 8), const Offset(-5, -14), faintStroke);
    canvas.restore();
  }

  void _drawMaleBarber(Canvas canvas) {
    final skinPaint = Paint()..color = _skin;
    final skinShadowPaint = Paint()..color = _skinShadow;
    final hairPaint = Paint()..color = _charcoal;
    final shirtPaint = Paint()..color = _charcoal;
    final apronPaint = Paint()..color = _coral;
    final pocketPaint = Paint()..color = _apronPocket;
    final linePaint = Paint()
      ..color = _charcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // Torso / dark t-shirt
    final torso = Path()
      ..moveTo(56, 110)
      ..quadraticBezierTo(60, 96, 86, 94)
      ..lineTo(118, 94)
      ..quadraticBezierTo(140, 96, 144, 118)
      ..lineTo(148, 214)
      ..lineTo(54, 214)
      ..close();
    canvas.drawPath(torso, shirtPaint);

    // Neck
    canvas.drawRect(const Rect.fromLTWH(92, 80, 20, 18), skinShadowPaint);

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(84, 42, 36, 44),
        const Radius.circular(18),
      ),
      skinPaint,
    );

    // Left ear
    canvas.drawCircle(const Offset(83, 64), 4.5, skinPaint);

    // Hair top & sidefade
    final hairPath = Path()
      ..moveTo(82, 59)
      ..quadraticBezierTo(82, 36, 102, 36)
      ..quadraticBezierTo(120, 36, 121, 56)
      ..quadraticBezierTo(112, 46, 94, 49)
      ..quadraticBezierTo(88, 52, 85, 62)
      ..close();
    canvas.drawPath(hairPath, hairPaint);

    // Full beard
    final beardPath = Path()
      ..moveTo(84, 64)
      ..quadraticBezierTo(83, 88, 102, 92)
      ..quadraticBezierTo(121, 90, 122, 65)
      ..quadraticBezierTo(114, 72, 102, 72)
      ..quadraticBezierTo(91, 72, 84, 64)
      ..close();
    canvas.drawPath(beardPath, hairPaint);

    // Facial details (eyes, brow, small smile inside beard)
    canvas.drawCircle(const Offset(99, 59), 1.4, hairPaint);
    canvas.drawCircle(const Offset(112, 59), 1.4, hairPaint);
    canvas.drawLine(const Offset(96, 54), const Offset(102, 54), linePaint);
    canvas.drawLine(const Offset(109, 54), const Offset(115, 54), linePaint);
    final smilePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(100, 72, 10, 5),
      0.1,
      math.pi - 0.2,
      false,
      smilePaint,
    );

    // Apron body + straps
    final apronStraps = Paint()
      ..color = _coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(80, 96), const Offset(78, 122), apronStraps);
    canvas.drawLine(const Offset(122, 96), const Offset(124, 122), apronStraps);

    final apronBody = Path()
      ..moveTo(74, 114)
      ..lineTo(128, 114)
      ..lineTo(136, 214)
      ..lineTo(66, 214)
      ..close();
    canvas.drawPath(apronBody, apronPaint);

    // Apron front pocket
    final pocket = Path()
      ..moveTo(81, 166)
      ..lineTo(121, 166)
      ..lineTo(121, 184)
      ..quadraticBezierTo(101, 200, 81, 184)
      ..close();
    canvas.drawPath(pocket, pocketPaint);

    // White mustache logo on barber's apron chest
    _drawMustacheEmblem(canvas, const Offset(101, 130), scale: 1.0);

    // Barber's folded left arm
    final leftArm = Path()
      ..moveTo(58, 116)
      ..quadraticBezierTo(48, 148, 60, 158)
      ..lineTo(108, 158)
      ..lineTo(108, 142)
      ..lineTo(74, 142)
      ..lineTo(74, 118)
      ..close();
    canvas.drawPath(leftArm, skinPaint);

    // Barber's right arm reaching up holding scissors/clipper
    final rightForearm = Path()
      ..moveTo(138, 114)
      ..quadraticBezierTo(150, 142, 132, 158)
      ..lineTo(116, 148)
      ..lineTo(126, 126)
      ..close();
    canvas.drawPath(rightForearm, skinShadowPaint);

    // Hand + barber scissors/trimmer held in right hand
    canvas.drawCircle(const Offset(122, 124), 8, skinPaint);
    final toolPaint = Paint()
      ..color = _charcoalSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(124, 118), const Offset(138, 102), toolPaint);
    canvas.drawLine(const Offset(127, 122), const Offset(144, 112), toolPaint);
  }

  void _drawFemaleStylist(Canvas canvas) {
    final skinPaint = Paint()..color = _skin;
    final skinShadowPaint = Paint()..color = _skinShadow;
    final hairPaint = Paint()..color = _charcoal;
    final topPaint = Paint()..color = _coral;
    final sleeveShadowPaint = Paint()..color = const Color(0xFFC94B45);
    final beltPaint = Paint()..color = _charcoalSoft;
    final linePaint = Paint()
      ..color = _charcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // Long back hair behind torso
    final backHair = Path()
      ..moveTo(174, 70)
      ..quadraticBezierTo(156, 98, 154, 152)
      ..lineTo(192, 156)
      ..lineTo(198, 72)
      ..close();
    canvas.drawPath(backHair, hairPaint);

    // Neck
    canvas.drawRect(const Rect.fromLTWH(180, 92, 16, 18), skinShadowPaint);

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(172, 58, 34, 40),
        const Radius.circular(17),
      ),
      skinPaint,
    );

    // Hair crown & bangs
    final hairCrown = Path()
      ..moveTo(171, 76)
      ..quadraticBezierTo(171, 51, 190, 51)
      ..quadraticBezierTo(208, 52, 207, 74)
      ..quadraticBezierTo(196, 63, 182, 68)
      ..quadraticBezierTo(176, 72, 173, 82)
      ..close();
    canvas.drawPath(hairCrown, hairPaint);
    canvas.drawCircle(const Offset(171, 78), 4.2, skinPaint);

    // Facial details
    canvas.drawCircle(const Offset(186, 75), 1.3, hairPaint);
    canvas.drawCircle(const Offset(198, 75), 1.3, hairPaint);
    canvas.drawArc(
      const Rect.fromLTWH(187, 83, 8, 5),
      0.1,
      math.pi - 0.2,
      false,
      linePaint,
    );

    // Coral top / tunic
    final tunic = Path()
      ..moveTo(164, 114)
      ..quadraticBezierTo(168, 104, 188, 104)
      ..quadraticBezierTo(212, 104, 218, 120)
      ..lineTo(222, 214)
      ..lineTo(162, 214)
      ..close();
    canvas.drawPath(tunic, topPaint);

    // White mustache emblem on stylist's chest
    _drawMustacheEmblem(canvas, const Offset(202, 128), scale: 0.88);

    // Dark waist tool belt + tucked scissors
    canvas.drawRect(const Rect.fromLTWH(162, 184, 60, 12), beltPaint);
    final scissorStroke = Paint()
      ..color = const Color(0xFFB5B8C2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(185, 179), 3.2, scissorStroke);
    canvas.drawCircle(const Offset(193, 179), 3.2, scissorStroke);
    canvas.drawLine(const Offset(186, 182), const Offset(191, 198), scissorStroke);
    canvas.drawLine(const Offset(192, 182), const Offset(187, 198), scissorStroke);

    // Right arm extended forward holding hair dryer
    final sleeve = Path()
      ..moveTo(166, 114)
      ..lineTo(154, 144)
      ..lineTo(176, 148)
      ..lineTo(184, 120)
      ..close();
    canvas.drawPath(sleeve, sleeveShadowPaint);

    final forearm = Path()
      ..moveTo(160, 142)
      ..quadraticBezierTo(174, 158, 212, 150)
      ..lineTo(212, 138)
      ..lineTo(172, 140)
      ..close();
    canvas.drawPath(forearm, skinPaint);

    // Hair dryer in hand
    canvas.save();
    canvas.translate(226, 126);
    canvas.rotate(-0.48);
    final dryerPaint = Paint()..color = _charcoal;
    final nozzlePaint = Paint()..color = _charcoalSoft;
    // Dryer barrel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, -10, 32, 18),
        const Radius.circular(8),
      ),
      dryerPaint,
    );
    // Dryer nozzle tip
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, -8, 12, 14),
        const Radius.circular(3),
      ),
      nozzlePaint,
    );
    // Dryer handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, 6, 10, 22),
        const Radius.circular(4),
      ),
      dryerPaint,
    );
    canvas.restore();

    // Hand gripping dryer handle
    canvas.drawCircle(const Offset(214, 144), 7, skinPaint);

    // Hair dryer cord looping down cleanly
    final cordPaint = Paint()
      ..color = _charcoalSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final cordPath = Path()
      ..moveTo(226, 146)
      ..cubicTo(244, 174, 240, 206, 224, 214);
    canvas.drawPath(cordPath, cordPaint);
  }

  void _drawMustacheEmblem(
    Canvas canvas,
    Offset center, {
    required double scale,
  }) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    final leftWing = Path()
      ..moveTo(0, 0)
      ..cubicTo(-5, -6, -13, -4, -15, 2)
      ..cubicTo(-10, 4, -4, 3, 0, 1)
      ..close();
    final rightWing = Path()
      ..moveTo(0, 0)
      ..cubicTo(5, -6, 13, -4, 15, 2)
      ..cubicTo(10, 4, 4, 3, 0, 1)
      ..close();

    canvas.drawPath(leftWing, paint);
    canvas.drawPath(rightWing, paint);
    canvas.restore();
  }

  void _drawGroundShadow(Canvas canvas, Size size) {
    final shadowLine = Paint()
      ..color = _charcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(28, size.height - 36),
      Offset(size.width - 28, size.height - 36),
      shadowLine,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
