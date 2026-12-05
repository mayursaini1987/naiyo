import 'dart:async';

import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/features/shared/splash/domain/entities/session_destination.dart';
import 'package:naiyo/features/shared/splash/domain/usecases/check_session_status_usecase.dart';

/// ViewModel coordinating the NAIYO splash animation and startup routing.
class SplashViewModel extends GetxController {
  SplashViewModel({
    required this._checkSessionStatusUseCase,
    this.splashDuration = const Duration(milliseconds: 2200),
  });

  final CheckSessionStatusUseCase _checkSessionStatusUseCase;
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
    final result = await _checkSessionStatusUseCase(const NoParams());
    if (isClosed) return;

    result.fold(
      onFailure: (_) => Get.offAllNamed(AppRoutes.welcome),
      onSuccess: (destination) {
        switch (destination) {
          case SessionDestination.welcome:
            Get.offAllNamed(AppRoutes.welcome);
          case SessionDestination.customerHome:
            Get.offAllNamed(AppRoutes.customerShell);
          case SessionDestination.ownerRegistration:
            Get.offAllNamed(AppRoutes.ownerRegistration);
          case SessionDestination.ownerDashboard:
            Get.offAllNamed(AppRoutes.ownerShell);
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
