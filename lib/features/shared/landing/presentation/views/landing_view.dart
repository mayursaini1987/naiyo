import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/landing/presentation/views/widgets/landing_phone_mockup.dart';

/// Landing screen shown after Splash when the user is not logged in.
class LandingView extends StatelessWidget {
  const LandingView({
    super.key,
    this.onGetStarted,
    this.onSignIn,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onSignIn;

  static const Color _whiteBackground = AppColorConstants.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _whiteBackground,
              AppColorConstants.white,
              AppColorConstants.white,
            ],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _LandingBrandBar(),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8.w, 4.h, 8.w, 0),
                  child: const LandingPhoneMockup(),
                ),
              ),
              _LandingBottomSheet(
                onGetStarted:
                    onGetStarted ?? () => Get.toNamed(AppRoutes.onboarding),
                onSignIn: onSignIn ?? () => Get.toNamed(AppRoutes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LandingBrandBar extends StatelessWidget {
  const _LandingBrandBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 10.h, 22.w, 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30.r,
                height: 30.r,
                decoration: const BoxDecoration(
                  color: AppColorConstants.espresso,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.content_cut_rounded,
                  size: 15.r,
                  color: AppColorConstants.accent,
                ),
              ),
              SizedBox(width: 9.w),
              Text(
                'NAIYO',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3.0.sp,
                  color: AppColorConstants.espresso,
                ),
              ),
            ],
          ),
          SizedBox(width: 10.w),
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColorConstants.dividerSand),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColorConstants.verifiedGreen,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: 7.w, height: 7.h),
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      'Smart Salon Care',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LandingBottomSheet extends StatelessWidget {
  const _LandingBottomSheet({
    required this.onGetStarted,
    required this.onSignIn,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).height < 700;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        border: const Border(
          top: BorderSide(color: AppColorConstants.dividerWarm),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.espresso.withValues(alpha: 0.09),
            blurRadius: 28.r,
            offset: Offset(0, -8.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            26.w,
            isCompact ? 12.h : 14.h,
            26.w,
            isCompact ? 16.h : 22.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColorConstants.dividerSand,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: isCompact ? 14.h : 20.h),
              Text.rich(
                TextSpan(
                  text: 'Your ',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColorConstants.espresso,
                    height: 1.25,
                  ),
                  children: [
                    TextSpan(
                      text: 'Ultimate Salon',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        color: AppColorConstants.primary,
                      ),
                    ),
                    TextSpan(
                      text: '\nBooking App',
                      style: TextStyle(fontSize: AppFontSizes.heading.sp),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isCompact ? 10.h : 12.h),
              Text(
                'Discover a world of beauty at your fingertips with NAIYO, the ultimate salon booking app.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.mutedBrown,
                  height: 1.45,
                ),
              ),
              SizedBox(height: isCompact ? 18.h : 24.h),
              SizedBox(
                height: 52.h,
                child: ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26.r),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          "Let's Get Started",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(Icons.arrow_forward_rounded, size: 18.r),
                    ],
                  ),
                ),
              ),
              SizedBox(height: isCompact ? 14.h : 18.h),
              AuthFooterLink(
                promptText: 'Already have an account? ',
                linkText: 'Sign In',
                onTap: onSignIn,
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
