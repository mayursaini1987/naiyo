import 'package:get/get.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/splash/data/datasources/splash_local_datasource.dart';
import 'package:naiyo/features/shared/splash/data/repositories/splash_repository_impl.dart';
import 'package:naiyo/features/shared/splash/domain/repositories/splash_repository.dart';
import 'package:naiyo/features/shared/splash/domain/usecases/check_session_status_usecase.dart';
import 'package:naiyo/features/shared/splash/presentation/viewmodels/splash_viewmodel.dart';

/// Dependency injection binding for the Splash screen.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashLocalDataSource>(
      () => SplashLocalDataSourceImpl(Get.find<StorageService>()),
    );
    Get.lazyPut<SplashRepository>(
      () => SplashRepositoryImpl(Get.find<SplashLocalDataSource>()),
    );
    Get.lazyPut<CheckSessionStatusUseCase>(
      () => CheckSessionStatusUseCase(Get.find<SplashRepository>()),
    );
    Get.lazyPut<SplashViewModel>(
      () => SplashViewModel(
        checkSessionStatusUseCase: Get.find<CheckSessionStatusUseCase>(),
      ),
    );
  }
}
