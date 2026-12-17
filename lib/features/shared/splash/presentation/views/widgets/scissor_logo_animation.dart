import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Displays the NAIYO wordmark with a scissor cutting through the letter "N".
class ScissorLogoAnimation extends StatefulWidget {
  const ScissorLogoAnimation({super.key, required this.showLogoReveal});

  final bool showLogoReveal;

  @override
  State<ScissorLogoAnimation> createState() => _ScissorLogoAnimationState();
}

class _ScissorLogoAnimationState extends State<ScissorLogoAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _cutProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _cutProgress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _cutProgress,
          builder: (context, _) {
            final t = _cutProgress.value;
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.translate(
                      offset: Offset(0, -6.h * t),
                      child: Transform.rotate(
                        angle: -0.08 * t,
                        child: Text(
                          'N',
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 6.w,
                            color: AppColorConstants.accent,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'AIYO',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 6.w,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: (-16 + (36 * t)).w,
                  top: (32 - (44 * t)).h,
                  child: Opacity(
                    opacity: t < 0.95 ? 1.0 : 0.0,
                    child: Transform.rotate(
                      angle: -0.65,
                      child: Icon(
                        Icons.content_cut_rounded,
                        color: AppColorConstants.accent,
                        size: 32.r,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: 20.h),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 450),
          opacity: widget.showLogoReveal ? 1.0 : 0.0,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
            margin: EdgeInsets.symmetric(horizontal: 24.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: AppColorConstants.accent.withValues(alpha: 0.6),
              ),
              color: AppColorConstants.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.content_cut,
                  color: AppColorConstants.accent,
                  size: 18.r,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    'Precision Grooming & Booking',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColorConstants.textSecondary,
                      fontSize: AppFontSizes.body.sp,
                      letterSpacing: 0.6.w,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
