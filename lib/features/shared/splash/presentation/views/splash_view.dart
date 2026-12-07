import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/shared/splash/presentation/controllers/splash_controller.dart';
import 'package:naiyo/features/shared/splash/presentation/views/widgets/scissor_logo_animation.dart';

/// Initial splash screen playing the NAIYO scissor-cutting animation.
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.primary,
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
