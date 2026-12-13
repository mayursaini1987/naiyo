import 'dart:async';

import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/features/shared/splash/data/models/session_destination.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository.dart';

/// Controller coordinating the NAIYO splash animation and startup routing.
class SplashController extends GetxController {
  SplashController({
    required this._repository,
    this.splashDuration = const Duration(milliseconds: 2200),
  });

  final SplashRepository _repository;
  final Duration splashDuration;

  final RxBool showLogoReveal = false.obs;
  Timer? _revealTimer;
  Timer? _navigationTimer;

  @override
  void onInit() {
    super.onInit();
    _startSequence();
  }

  void _startSequence() {
    _revealTimer = Timer(
      Duration(milliseconds: (splashDuration.inMilliseconds * 0.55).round()),
      () {
        if (!isClosed) {
          showLogoReveal.value = true;
        }
      },
    );

    _navigationTimer = Timer(splashDuration, _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (isClosed) return;
    final result = await _repository.checkSessionStatus();
    if (isClosed) return;

    result.fold(
      onFailure: (_) => Get.offAllNamed(AppRoutes.landing),
      onSuccess: (destination) {
        switch (destination) {
          case SessionDestination.landing:
            Get.offAllNamed(AppRoutes.landing);
          case SessionDestination.login:
            Get.offAllNamed(AppRoutes.login);
          case SessionDestination.customerHome:
            Get.offAllNamed(AppRoutes.customerShell);
          case SessionDestination.merchantRegistration:
            Get.offAllNamed(AppRoutes.merchantRegistration);
          case SessionDestination.merchantDashboard:
            Get.offAllNamed(AppRoutes.merchantShell);
        }
      },
    );
  }

  @override
  void onClose() {
    _revealTimer?.cancel();
    _navigationTimer?.cancel();
    super.onClose();
  }
}
