import 'package:flutter/material.dart';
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
                      offset: Offset(0, -6 * t),
                      child: Transform.rotate(
                        angle: -0.08 * t,
                        child: const Text(
                          'N',
                          style: TextStyle(
                            fontSize: AppFontSizes.displayLarge,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 6,
                            color: AppColorConstants.accent,
                          ),
                        ),
                      ),
                    ),
                    const Text(
                      'AIYO',
                      style: TextStyle(
                        fontSize: AppFontSizes.displayLarge,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 6,
                        color: AppColorConstants.white,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: -16 + (36 * t),
                  top: 32 - (44 * t),
                  child: Opacity(
                    opacity: t < 0.95 ? 1.0 : 0.0,
                    child: Transform.rotate(
                      angle: -0.65,
                      child: const Icon(
                        Icons.content_cut_rounded,
                        color: AppColorConstants.accent,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 450),
          opacity: widget.showLogoReveal ? 1.0 : 0.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColorConstants.accent.withValues(alpha: 0.6)),
              color: AppColorConstants.whiteGlass,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.content_cut, color: AppColorConstants.accent, size: 18),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Precision Grooming & Booking',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColorConstants.white70,
                      fontSize: AppFontSizes.label,
                      letterSpacing: 0.6,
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
