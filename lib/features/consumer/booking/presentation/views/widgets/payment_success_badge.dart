import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';

/// Animated coral confirmation badge with a scaling circle, celebratory ripple,
/// and progressive stroke-drawn checkmark.
class PaymentSuccessBadge extends StatelessWidget {
  const PaymentSuccessBadge({
    super.key,
    required this.progress,
    this.size,
  });

  /// Overall animation progress from `0.0` to `1.0`.
  final Animation<double> progress;

  /// Diameter of the primary coral badge circle.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? 108.r;
    final circleScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: progress,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );
    final rippleProgress = CurvedAnimation(
      parent: progress,
      curve: const Interval(0.12, 0.72, curve: Curves.easeOutCubic),
    );
    final checkProgress = CurvedAnimation(
      parent: progress,
      curve: const Interval(0.28, 0.68, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final rippleValue = rippleProgress.value;
        final rippleOpacity =
            (rippleValue > 0 && rippleValue < 1) ? (1.0 - rippleValue) * 0.28 : 0.0;
        final rippleDiameter = resolvedSize + (44.r * rippleValue);

        return SizedBox(
          width: resolvedSize + 48.r,
          height: resolvedSize + 48.r,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (rippleOpacity > 0)
                Container(
                  width: rippleDiameter,
                  height: rippleDiameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColorConstants.primary.withValues(alpha: rippleOpacity),
                      width: 3.5.r * (1.0 - rippleValue * 0.5),
                    ),
                  ),
                ),
              Transform.scale(
                scale: circleScale.value,
                child: Container(
                  width: resolvedSize,
                  height: resolvedSize,
                  decoration: const BoxDecoration(
                    color: AppColorConstants.primary,
                    shape: BoxShape.circle,
                  ),
                  child: CustomPaint(
                    painter: _AnimatedCheckmarkPainter(
                      progress: checkProgress.value,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedCheckmarkPainter extends CustomPainter {
  const _AnimatedCheckmarkPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final fullPath = Path()
      ..moveTo(size.width * 0.31, size.height * 0.51)
      ..lineTo(size.width * 0.44, size.height * 0.64)
      ..lineTo(size.width * 0.70, size.height * 0.37);

    final paint = Paint()
      ..color = AppColorConstants.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.088
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in fullPath.computeMetrics()) {
      final drawnPath = metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
      canvas.drawPath(drawnPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
