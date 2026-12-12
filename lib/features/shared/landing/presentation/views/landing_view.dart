import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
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

  static const Color _backdropGrey = Color(0xFFF7F7F9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backdropGrey,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: LandingPhoneMockup(),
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
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text.rich(
                TextSpan(
                  text: 'Your ',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading,
                    fontWeight: FontWeight.w700,
                    color: AuthViewPalette.textDark,
                    height: 1.25,
                  ),
                  children: [
                    TextSpan(
                      text: 'Ultimate Salon',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading,
                        color: AuthViewPalette.primaryCoral,
                      ),
                    ),
                    TextSpan(
                      text: '\nBooking App',
                      style: TextStyle(fontSize: AppFontSizes.heading),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              const Text(
                'Discover a world of beauty at your fingertips with NAIYO, the ultimate salon booking app.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body,
                  color: AuthViewPalette.textGrey,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 26),
              AuthPrimaryButton(
                label: "Let's Get Started",
                isLoading: false,
                onPressed: onGetStarted,
              ),
              const SizedBox(height: 20),
              AuthFooterLink(
                promptText: 'Already have an account? ',
                linkText: 'Sign In',
                onTap: onSignIn,
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}
