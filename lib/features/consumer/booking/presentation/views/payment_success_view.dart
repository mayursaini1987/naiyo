import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/payment_success_badge.dart';

/// Confirmation screen displayed immediately after a booking payment succeeds.
class PaymentSuccessView extends StatefulWidget {
  const PaymentSuccessView({super.key});

  @override
  State<PaymentSuccessView> createState() => _PaymentSuccessViewState();
}

class _PaymentSuccessViewState extends State<PaymentSuccessView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationStarted) return;
    _animationStarted = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _CircleBackButton(onTap: Get.back<void>),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 28.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PaymentSuccessBadge(progress: _controller),
                      SizedBox(height: 12.h),
                      _StaggeredEntrance(
                        controller: _controller,
                        start: 0.44,
                        end: 0.78,
                        beginOffsetY: 14.h,
                        child: Text(
                          'Request Sent!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      _StaggeredEntrance(
                        controller: _controller,
                        start: 0.54,
                        end: 0.88,
                        beginOffsetY: 14.h,
                        child: Text(
                          'Your booking request has been sent to the salon for approval.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            color: AppColorConstants.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      _StaggeredEntrance(
                        controller: _controller,
                        start: 0.60,
                        end: 0.94,
                        beginOffsetY: 12.h,
                        child: Text(
                          'No payment charged yet — we’ll ask for payment once the salon confirms your booking.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColorConstants.primary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _StaggeredEntrance(
              controller: _controller,
              start: 0.64,
              end: 1.0,
              beginOffsetY: 18.h,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: () => Get.offAllNamed(
                        AppRoutes.customerShell,
                        arguments: const {'tabIndex': 2},
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: Size.fromHeight(54.h),
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: Text(
                        'View My Bookings',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            Get.offAllNamed(AppRoutes.customerShell),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColorConstants.primary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 10.h,
                          ),
                        ),
                        child: Text(
                          'Back to home',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Back',
      button: true,
      child: Material(
        color: AppColorConstants.white,
        shape: const CircleBorder(
          side: BorderSide(color: AppColorConstants.border),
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
              color: AppColorConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({
    required this.controller,
    required this.start,
    required this.end,
    required this.beginOffsetY,
    required this.child,
  });

  final AnimationController controller;
  final double start;
  final double end;
  final double beginOffsetY;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, beginOffsetY * (1.0 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
