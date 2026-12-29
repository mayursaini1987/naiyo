import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Interactive Spin & Win grooming perks wheel card.
class SpinWheelCard extends StatelessWidget {
  const SpinWheelCard({
    super.key,
    required this.freeSpinsAvailable,
    required this.wheelTurns,
    required this.isSpinning,
    required this.lastPrizeLabel,
    required this.onSpinTap,
  });

  final int freeSpinsAvailable;
  final double wheelTurns;
  final bool isSpinning;
  final String? lastPrizeLabel;
  final VoidCallback onSpinTap;

  @override
  Widget build(BuildContext context) {
    final canSpin = freeSpinsAvailable > 0 && !isSpinning;

    return Container(
      padding: EdgeInsets.all(22.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            freeSpinsAvailable > 0
                ? '$freeSpinsAvailable Free Spin Available'
                : 'Spin Used · Come Back After Next Cut',
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w600,
              color: freeSpinsAvailable > 0
                  ? AppColorConstants.verifiedGreen
                  : AppColorConstants.textSecondary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Spin & Win Grooming Perks',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 18.h),
          SizedBox(
            width: 178.r,
            height: 184.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 6.r,
                  child: AnimatedRotation(
                    turns: wheelTurns,
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    child: SizedBox(
                      width: 170.r,
                      height: 170.r,
                      child: CustomPaint(
                        painter: _WheelSegmentsPainter(),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  child: CustomPaint(
                    size: Size(14.r, 14.r),
                    painter: _TopPointerPainter(),
                  ),
                ),
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: AppColorConstants.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColorConstants.white,
                      width: 3.r,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (lastPrizeLabel != null) ...[
            SizedBox(height: 10.h),
            Text(
              'Won: $lastPrizeLabel',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.verifiedGreen,
              ),
            ),
          ],
          SizedBox(height: 18.h),
          ElevatedButton(
            onPressed: canSpin ? onSpinTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColorConstants.primary,
              foregroundColor: AppColorConstants.white,
              minimumSize: Size.fromHeight(48.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26.r),
              ),
              elevation: 0,
            ),
            child: Text(
              canSpin ? 'Spin the Wheel' : 'Spin Claimed',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WheelSegmentsPainter extends CustomPainter {
  static const List<Color> _segmentColors = [
    AppColorConstants.white,
    AppColorConstants.primary,
    AppColorConstants.secondaryContainer,
    AppColorConstants.textPrimary,
    AppColorConstants.white,
    AppColorConstants.surface,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const sweep = (2 * math.pi) / 6;

    for (var i = 0; i < 6; i++) {
      final startAngle = -math.pi / 2 + (i * sweep);
      final fillPaint = Paint()
        ..color = _segmentColors[i]
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, startAngle, sweep, true, fillPaint);
    }

    final borderPaint = Paint()
      ..color = AppColorConstants.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.r;
    canvas.drawCircle(center, radius - 1.r, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = AppColorConstants.verifiedGreen,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
