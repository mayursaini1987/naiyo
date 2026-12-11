import 'package:get/get.dart';
import 'package:naiyo/features/shared/onboarding/presentation/controllers/onboarding_controller.dart';

/// Registers dependencies for the onboarding slider screen.
class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(OnboardingController.new);
  }
}
