import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/shared/onboarding/data/models/onboarding_slide.dart';

/// Controller managing page state and navigation for the onboarding slider.
class OnboardingController extends GetxController {
  OnboardingController({List<OnboardingSlide>? slides})
    : slides = slides ?? OnboardingSlide.defaultSlides;

  final List<OnboardingSlide> slides;
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  int get totalPages => slides.length;
  bool get isFirstPage => currentPage.value == 0;
  bool get isLastPage => currentPage.value >= slides.length - 1;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  Future<void> goToPage(int index) async {
    if (index < 0 || index >= slides.length) return;
    if (!pageController.hasClients) {
      currentPage.value = index;
      return;
    }
    await pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> nextPage() async {
    if (isLastPage) {
      completeOnboarding();
      return;
    }
    await goToPage(currentPage.value + 1);
  }

  Future<void> previousPage() async {
    if (isFirstPage) return;
    await goToPage(currentPage.value - 1);
  }

  void skipOnboarding() {
    completeOnboarding();
  }

  void completeOnboarding() {
    Get.offNamed(AppRoutes.signUp);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
