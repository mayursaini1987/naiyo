import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/onboarding/data/models/onboarding_slide.dart';
import 'package:naiyo/features/shared/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/widgets/onboarding_booking_illustration.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/widgets/onboarding_chat_illustration.dart';
import 'package:naiyo/features/shared/onboarding/presentation/views/widgets/onboarding_stylists_illustration.dart';

/// Multi-slide onboarding carousel with Skip, dot indicators, and slide controls.
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  static const Color _inactiveDotColor = AppColorConstants.secondaryContainer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                itemCount: controller.totalPages,
                onPageChanged: controller.onPageChanged,
                itemBuilder: (context, index) {
                  return _OnboardingSlideBody(slide: controller.slides[index]);
                },
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 16.w, 4.h),
      child: Align(
        alignment: Alignment.centerRight,
        child: Obx(
          () => AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: controller.isLastPage ? 0.0 : 1.0,
            child: IgnorePointer(
              ignoring: controller.isLastPage,
              child: TextButton(
                onPressed: controller.skipOnboarding,
                style: TextButton.styleFrom(
                  foregroundColor: AuthViewPalette.primaryCoral,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                ),
                child: Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w500,
                    color: AuthViewPalette.primaryCoral,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 28.h),
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 48.r,
              height: 48.r,
              child: controller.isFirstPage
                  ? null
                  : _CircleNavButton(
                      semanticLabel: 'Previous',
                      icon: Icons.arrow_back_rounded,
                      filled: false,
                      onTap: controller.previousPage,
                    ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < controller.totalPages; i++) ...[
                  GestureDetector(
                    onTap: () => controller.goToPage(i),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 8.h,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: controller.currentPage.value == i ? 10.r : 8.r,
                        height: controller.currentPage.value == i ? 10.r : 8.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: controller.currentPage.value == i
                              ? AuthViewPalette.primaryCoral
                              : _inactiveDotColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            _CircleNavButton(
              semanticLabel: controller.isLastPage ? 'Get Started' : 'Next',
              icon: Icons.arrow_forward_rounded,
              filled: true,
              onTap: controller.nextPage,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideBody extends StatelessWidget {
  const _OnboardingSlideBody({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Column(
        children: [
          const Spacer(flex: 2),
          Flexible(
            flex: 8,
            child: Center(
              child: _buildVisual(),
            ),
          ),
          const Spacer(flex: 2),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AuthViewPalette.textDark,
              height: 1.25,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            slide.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              color: AuthViewPalette.textGrey,
              height: 1.45,
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  Widget _buildVisual() {
    switch (slide.visualType) {
      case OnboardingVisualType.stylistsIllustration:
        return const OnboardingStylistsIllustration();
      case OnboardingVisualType.bookingIllustration:
        return const OnboardingBookingIllustration();
      case OnboardingVisualType.chatIllustration:
        return const OnboardingChatIllustration();
    }
  }
}

class _CircleNavButton extends StatelessWidget {
  const _CircleNavButton({
    required this.semanticLabel,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String semanticLabel;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: filled ? AuthViewPalette.primaryCoral : Colors.white,
        shape: filled
            ? const CircleBorder()
            : CircleBorder(
                side: BorderSide(
                  color: AuthViewPalette.primaryCoral,
                  width: 1.4.r,
                ),
              ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48.r,
            height: 48.r,
            child: Icon(
              icon,
              size: 22.r,
              color: filled ? Colors.white : AuthViewPalette.primaryCoral,
            ),
          ),
        ),
      ),
    );
  }
}
