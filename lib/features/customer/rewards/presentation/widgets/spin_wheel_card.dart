import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';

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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Text(
            freeSpinsAvailable > 0
                ? '$freeSpinsAvailable Free Spin Available'
                : 'Spin Used · Come Back After Next Cut',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: freeSpinsAvailable > 0
                  ? AppColors.verifiedGreen
                  : AppColors.mutedBrown,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Spin & Win Grooming Perks',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: 178,
            height: 184,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 6,
                  child: AnimatedRotation(
                    turns: wheelTurns,
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    child: SizedBox(
                      width: 170,
                      height: 170,
                      child: CustomPaint(
                        painter: _WheelSegmentsPainter(),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  child: CustomPaint(
                    size: const Size(14, 14),
                    painter: _TopPointerPainter(),
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.espresso,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ],
            ),
          ),
          if (lastPrizeLabel != null) ...[
            const SizedBox(height: 10),
            Text(
              'Won: $lastPrizeLabel',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.verifiedGreen,
              ),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: canSpin ? onSpinTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.espresso,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              elevation: 0,
            ),
            child: Text(
              canSpin ? 'Spin the Wheel' : 'Spin Claimed',
              style: const TextStyle(
                fontSize: 14.5,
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
    Color(0xFFFFFFFF),
    AppColors.espresso,
    AppColors.creamBadge,
    AppColors.verifiedGreen,
    Color(0xFFFFFFFF),
    Color(0xFFE7DDD5),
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
      ..color = AppColors.espresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 1, borderPaint);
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
      Paint()..color = AppColors.verifiedGreen,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
