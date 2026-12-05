import 'package:get/get.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository_impl.dart';
import 'package:naiyo/features/shared/splash/presentation/controllers/splash_controller.dart';

/// Dependency injection binding for the Splash screen.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashRepository>(
      () => SplashRepositoryImpl(Get.find<StorageService>()),
    );
    Get.lazyPut<SplashController>(
      () => SplashController(repository: Get.find<SplashRepository>()),
    );
  }
}
