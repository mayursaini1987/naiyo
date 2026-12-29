import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Shared palette tokens used across the Sign In and Sign Up screens.
abstract final class AuthViewPalette {
  static const Color primaryCoral = AppColorConstants.primary;
  static const Color textDark = AppColorConstants.textPrimary;
  static const Color textGrey = AppColorConstants.textSecondary;
  static const Color borderGrey = AppColorConstants.border;
}

/// Consistent input text style matching hint typography across auth fields.
TextStyle get authInputTextStyle => TextStyle(
  fontSize: AppFontSizes.body.sp,
  color: AuthViewPalette.textDark,
);

/// Builds the consistent rounded outline decoration for auth text fields.
InputDecoration authInputDecoration({
  required String hintText,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    filled: true,
    fillColor: Colors.white,
    hintText: hintText,
    hintStyle: TextStyle(
      color: AuthViewPalette.textGrey,
      fontSize: AppFontSizes.body.sp,
    ),
    errorStyle: TextStyle(
      color: Colors.redAccent,
      fontSize: AppFontSizes.caption.sp,
    ),
    suffixIcon: suffixIcon,
    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(
        color: AuthViewPalette.borderGrey,
        width: 1.r,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(
        color: AuthViewPalette.primaryCoral,
        width: 1.2.r,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(color: Colors.redAccent, width: 1.r),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(color: Colors.redAccent, width: 1.2.r),
    ),
  );
}

/// Circular back button shared across secondary auth screens.
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Back',
      button: true,
      child: Material(
        color: Colors.white,
        shape: CircleBorder(
          side: BorderSide(color: AuthViewPalette.borderGrey, width: 1.r),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42.r,
            height: 42.r,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20.r,
              color: AuthViewPalette.textDark,
            ),
          ),
        ),
      ),
    );
  }
}

/// Consistent label above auth text fields.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: AppFontSizes.body.sp,
        fontWeight: FontWeight.w500,
        color: AuthViewPalette.textDark,
      ),
    );
  }
}

/// Full-width primary pill button for Sign In / Sign Up submission.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
    this.height,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final resolvedHeight = height ?? 52.h;
    return SizedBox(
      height: resolvedHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthViewPalette.primaryCoral,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size.fromHeight(resolvedHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(resolvedHeight / 2),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 22.r,
                width: 22.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5.r,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

/// Centered divider label ("Or sign in with" / "Or sign up with").
class AuthSocialDivider extends StatelessWidget {
  const AuthSocialDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: AuthViewPalette.borderGrey,
            thickness: 1.r,
            indent: 24.w,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AuthViewPalette.textGrey.withValues(alpha: 0.9),
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: AuthViewPalette.borderGrey,
            thickness: 1.r,
            endIndent: 24.w,
          ),
        ),
      ],
    );
  }
}

/// Row of circular Apple and Google auth buttons.
class AuthSocialButtonsRow extends StatelessWidget {
  const AuthSocialButtonsRow({
    super.key,
    required this.onSocialTap,
    this.useMulticolorGoogle = true,
    this.activeProvider,
    this.isDisabled = false,
    this.buttonSize,
  });

  final ValueChanged<String> onSocialTap;
  final bool useMulticolorGoogle;
  final String? activeProvider;
  final bool isDisabled;
  final double? buttonSize;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = buttonSize ?? 56.r;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialCircleButton(
          semanticLabel: 'Continue with Apple',
          size: resolvedSize,
          isLoading: activeProvider == 'apple',
          onTap: isDisabled ? null : () => onSocialTap('apple'),
          child: Icon(
            Icons.apple,
            size: resolvedSize * 0.5,
            color: Colors.black,
          ),
        ),
        SizedBox(width: 18.w),
        _SocialCircleButton(
          semanticLabel: 'Continue with Google',
          size: resolvedSize,
          isLoading: activeProvider == 'google',
          onTap: isDisabled ? null : () => onSocialTap('google'),
          child: useMulticolorGoogle
              ? _GoogleLogoMark(size: resolvedSize * 0.41)
              : Text(
                  'G',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFDB4437),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Footer prompt with an underlined primary action link.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.promptText,
    required this.linkText,
    required this.onTap,
  });

  final String promptText;
  final String linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            promptText,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              color: AuthViewPalette.textDark,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              linkText,
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                color: AuthViewPalette.primaryCoral,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: AuthViewPalette.primaryCoral,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialCircleButton extends StatelessWidget {
  const _SocialCircleButton({
    required this.semanticLabel,
    required this.size,
    required this.onTap,
    required this.child,
    this.isLoading = false,
  });

  final String semanticLabel;
  final double size;
  final VoidCallback? onTap;
  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AuthViewPalette.borderGrey, width: 1.r),
            ),
            alignment: Alignment.center,
            child: isLoading
                ? SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2.r,
                      color: AuthViewPalette.primaryCoral,
                    ),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}

class _GoogleLogoMark extends StatelessWidget {
  const _GoogleLogoMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.20;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red top-right/top arc
    canvas.drawArc(
      rect,
      -math.pi * 0.85,
      math.pi * 0.65,
      false,
      arcPaint(const Color(0xFFEA4335)),
    );
    // Yellow left arc
    canvas.drawArc(
      rect,
      math.pi * 0.65,
      math.pi * 0.50,
      false,
      arcPaint(const Color(0xFFFBBC05)),
    );
    // Green bottom arc
    canvas.drawArc(
      rect,
      math.pi * 0.15,
      math.pi * 0.50,
      false,
      arcPaint(const Color(0xFF34A853)),
    );
    // Blue right-bottom arc
    canvas.drawArc(
      rect,
      -0.02,
      math.pi * 0.25,
      false,
      arcPaint(const Color(0xFF4285F4)),
    );

    // Blue horizontal crossbar of the "G"
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final barTop = center.dy - strokeWidth / 2;
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx,
        barTop,
        size.width - strokeWidth * 0.08,
        barTop + strokeWidth,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
