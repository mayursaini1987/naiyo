import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/shared/splash/presentation/viewmodels/splash_viewmodel.dart';
import 'package:naiyo/features/shared/splash/presentation/widgets/scissor_logo_animation.dart';

/// Initial splash screen playing the NAIYO scissor-cutting animation.
class SplashView extends GetView<SplashViewModel> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Obx(
          () => ScissorLogoAnimation(
            showLogoReveal: controller.showLogoReveal.value,
          ),
        ),
      ),
    );
  }
}
