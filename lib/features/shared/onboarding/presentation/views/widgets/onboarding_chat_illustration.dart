import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Vector illustration for Slide 3 ("Connect and Converse with Salons").
class OnboardingChatIllustration extends StatelessWidget {
  const OnboardingChatIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 320.r,
        height: 250.r,
        child: CustomPaint(
          painter: _ChatIllustrationPainter(),
        ),
      ),
    );
  }
}

class _ChatIllustrationPainter extends CustomPainter {
  static const Color _coral = AuthViewPalette.primaryCoral;
  static const Color _coralSoft = Color(0xFFF48983);
  static const Color _charcoal = Color(0xFF202124);
  static const Color _bubbleDark = Color(0xFF43454A);
  static const Color _skin = Color(0xFFF3BA9B);
  static const Color _bgBubble = Color(0xFFF0F0F3);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320.0, size.height / 250.0);
    _drawBackgroundDecorations(canvas);
    _drawPhoneFrame(canvas);
    _drawTopCoralChatBubble(canvas);
    _drawBottomDarkChatBubble(canvas);
    canvas.restore();
  }

  void _drawBackgroundDecorations(Canvas canvas) {
    final faintFill = Paint()..color = _bgBubble;
    final faintLine = Paint()
      ..color = const Color(0xFFE0E1E6)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Background faint chat bubbles
    _drawChatBubbleShape(
      canvas,
      const Rect.fromLTWH(38, 36, 90, 26),
      faintFill,
      tailOnLeft: false,
    );
    _drawChatBubbleShape(
      canvas,
      const Rect.fromLTWH(38, 128, 72, 26),
      faintFill,
      tailOnLeft: true,
    );
    _drawChatBubbleShape(
      canvas,
      const Rect.fromLTWH(160, 198, 90, 26),
      faintFill,
      tailOnLeft: false,
    );

    // Faint text lines inside top-left bubble
    canvas.drawLine(const Offset(48, 46), const Offset(108, 46), faintLine);
    canvas.drawLine(const Offset(48, 52), const Offset(92, 52), faintLine);

    // Small dark botanical branch top-left of phone
    final stemPaint = Paint()
      ..color = _charcoal
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(100, 108), const Offset(82, 86), stemPaint);
    final leafPaint = Paint()..color = _charcoal;
    const darkLeaves = [
      (x: 82.0, y: 84.0, angle: -0.4),
      (x: 88.0, y: 95.0, angle: -0.9),
      (x: 94.0, y: 89.0, angle: 0.3),
    ];
    for (final leaf in darkLeaves) {
      canvas.save();
      canvas.translate(leaf.x, leaf.y);
      canvas.rotate(leaf.angle);
      canvas.drawOval(const Rect.fromLTWH(-3, -6, 6, 11), leafPaint);
      canvas.restore();
    }

    // Subtle sparkle rays top-right above phone
    canvas.drawLine(const Offset(198, 36), const Offset(206, 22), faintLine);
    canvas.drawLine(const Offset(207, 42), const Offset(218, 34), faintLine);

    // Large coral botanical leaf bottom-right behind phone
    final coralLeaf = Path()
      ..moveTo(192, 198)
      ..quadraticBezierTo(198, 166, 214, 152)
      ..quadraticBezierTo(222, 158, 220, 166)
      ..quadraticBezierTo(234, 140, 246, 144)
      ..quadraticBezierTo(252, 152, 236, 174)
      ..quadraticBezierTo(248, 166, 250, 176)
      ..quadraticBezierTo(244, 192, 214, 200)
      ..close();
    canvas.drawPath(coralLeaf, Paint()..color = _coral);
    canvas.drawLine(
      const Offset(194, 198),
      const Offset(234, 162),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawPhoneFrame(Canvas canvas) {
    final bezelPaint = Paint()..color = _charcoal;
    final screenPaint = Paint()..color = Colors.white;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(106, 44, 108, 170),
        const Radius.circular(14),
      ),
      bezelPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(110, 48, 100, 162),
        const Radius.circular(11),
      ),
      screenPaint,
    );

    // Notch
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(142, 48, 36, 7),
        const Radius.circular(4),
      ),
      bezelPaint,
    );

    // Three typing indicator dots near bottom of phone screen
    final dotPaint = Paint()..color = _charcoal;
    canvas.drawCircle(const Offset(154, 196), 1.8, dotPaint);
    canvas.drawCircle(const Offset(160, 196), 1.8, dotPaint);
    canvas.drawCircle(const Offset(166, 196), 1.8, dotPaint);
  }

  void _drawTopCoralChatBubble(Canvas canvas) {
    const bubbleRect = Rect.fromLTWH(122, 82, 144, 42);
    _drawChatBubbleShape(
      canvas,
      bubbleRect,
      Paint()..color = _coral,
      tailOnLeft: true,
    );

    // Faint message lines inside coral bubble
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(136, 97), const Offset(194, 97), linePaint);
    canvas.drawLine(const Offset(136, 105), const Offset(186, 105), linePaint);
    canvas.drawLine(const Offset(136, 113), const Offset(168, 113), linePaint);

    // Man bust on right side of coral bubble
    const center = Offset(234, 92);
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(234, 96), radius: 28))
        ..addRect(const Rect.fromLTWH(204, 42, 66, 56)),
    );

    // Dark striped shirt shoulders
    final shirt = Path()
      ..moveTo(212, 100)
      ..quadraticBezierTo(218, 86, 234, 86)
      ..quadraticBezierTo(250, 86, 256, 104)
      ..lineTo(254, 126)
      ..lineTo(214, 126)
      ..close();
    canvas.drawPath(shirt, Paint()..color = _charcoal);

    // Stripes
    final stripe = Paint()
      ..color = const Color(0xFF56585E)
      ..strokeWidth = 1.6;
    canvas.drawLine(const Offset(216, 98), const Offset(250, 98), stripe);
    canvas.drawLine(const Offset(216, 107), const Offset(250, 107), stripe);

    // Neck & Head
    canvas.drawRect(const Rect.fromLTWH(230, 74, 9, 14), Paint()..color = _skin);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(224, 52, 21, 25),
        const Radius.circular(10),
      ),
      Paint()..color = _skin,
    );

    // Hair
    final hair = Path()
      ..moveTo(224, 62)
      ..quadraticBezierTo(224, 46, 236, 47)
      ..quadraticBezierTo(248, 48, 246, 64)
      ..quadraticBezierTo(240, 56, 229, 58)
      ..close();
    canvas.drawPath(hair, Paint()..color = _charcoal);

    // Eyes
    canvas.drawCircle(const Offset(232, 63), 1.1, Paint()..color = _charcoal);
    canvas.drawCircle(const Offset(239, 63), 1.1, Paint()..color = _charcoal);

    // Arm holding phone on right
    canvas.drawLine(
      const Offset(246, 114),
      const Offset(260, 94),
      Paint()
        ..color = _skin
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(258, 92),
      const Offset(264, 82),
      Paint()
        ..color = _charcoal
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    // Keep unused center referenced cleanly
    assert(center.dx > 0);
  }

  void _drawBottomDarkChatBubble(Canvas canvas) {
    const bubbleRect = Rect.fromLTWH(76, 140, 144, 42);
    _drawChatBubbleShape(
      canvas,
      bubbleRect,
      Paint()..color = _bubbleDark,
      tailOnLeft: false,
    );

    // Faint message lines inside dark bubble
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(138, 155), const Offset(202, 155), linePaint);
    canvas.drawLine(const Offset(138, 163), const Offset(194, 163), linePaint);
    canvas.drawLine(const Offset(138, 171), const Offset(174, 171), linePaint);

    // Woman bust on left side of dark bubble
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(104, 156), radius: 26))
        ..addRect(const Rect.fromLTWH(72, 108, 60, 52)),
    );

    // Hair back
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(89, 116, 30, 32),
        const Radius.circular(14),
      ),
      Paint()..color = _charcoal,
    );

    // Coral striped shirt
    final shirt = Path()
      ..moveTo(84, 156)
      ..quadraticBezierTo(90, 144, 104, 144)
      ..quadraticBezierTo(120, 144, 126, 160)
      ..lineTo(124, 182)
      ..lineTo(84, 182)
      ..close();
    canvas.drawPath(shirt, Paint()..color = _coral);

    final stripe = Paint()
      ..color = _coralSoft
      ..strokeWidth = 1.6;
    canvas.drawLine(const Offset(86, 156), const Offset(122, 156), stripe);
    canvas.drawLine(const Offset(86, 165), const Offset(122, 165), stripe);

    // Neck & Head
    canvas.drawRect(const Rect.fromLTWH(100, 134, 8, 12), Paint()..color = _skin);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(94, 116, 20, 22),
        const Radius.circular(9),
      ),
      Paint()..color = _skin,
    );

    // Hair bangs
    final bangs = Path()
      ..moveTo(94, 126)
      ..quadraticBezierTo(95, 112, 105, 112)
      ..quadraticBezierTo(115, 113, 114, 126)
      ..quadraticBezierTo(106, 120, 98, 123)
      ..close();
    canvas.drawPath(bangs, Paint()..color = _charcoal);

    // Eyes & smile
    canvas.drawCircle(const Offset(101, 126), 1.1, Paint()..color = _charcoal);
    canvas.drawCircle(const Offset(108, 126), 1.1, Paint()..color = _charcoal);
    canvas.drawArc(
      const Rect.fromLTWH(102, 131, 5, 3),
      0.1,
      math.pi - 0.2,
      false,
      Paint()
        ..color = _charcoal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Arm holding phone on left
    canvas.drawLine(
      const Offset(94, 170),
      const Offset(82, 150),
      Paint()
        ..color = _skin
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(83, 148),
      const Offset(77, 138),
      Paint()
        ..color = _charcoal
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _drawChatBubbleShape(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    required bool tailOnLeft,
  }) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)));
    if (tailOnLeft) {
      path
        ..moveTo(rect.left + 12, rect.bottom)
        ..lineTo(rect.left + 12, rect.bottom + 8)
        ..lineTo(rect.left + 21, rect.bottom)
        ..close();
    } else {
      path
        ..moveTo(rect.right - 22, rect.bottom)
        ..lineTo(rect.right - 14, rect.bottom + 8)
        ..lineTo(rect.right - 14, rect.bottom)
        ..close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
