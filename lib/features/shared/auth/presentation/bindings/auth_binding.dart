import 'package:get/get.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/datasources/auth_local_datasource.dart';
import 'package:naiyo/features/shared/auth/data/datasources/auth_remote_datasource.dart';
import 'package:naiyo/features/shared/auth/data/repositories/auth_repository_impl.dart';
import 'package:naiyo/features/shared/auth/domain/repositories/auth_repository.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/request_permissions_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/send_otp_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:naiyo/features/shared/auth/presentation/viewmodels/auth_viewmodel.dart';

/// Registers the shared auth & onboarding dependencies across the multi-step flow.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthRemoteDataSource>()) {
      Get.lazyPut<AuthRemoteDataSource>(AuthRemoteDataSourceImpl.new);
    }
    if (!Get.isRegistered<AuthLocalDataSource>()) {
      Get.lazyPut<AuthLocalDataSource>(
        () => AuthLocalDataSourceImpl(Get.find<StorageService>()),
      );
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => AuthRepositoryImpl(
          remoteDataSource: Get.find<AuthRemoteDataSource>(),
          localDataSource: Get.find<AuthLocalDataSource>(),
          permissionService: Get.find<PermissionService>(),
        ),
      );
    }
    if (!Get.isRegistered<SendOtpUseCase>()) {
      Get.lazyPut(() => SendOtpUseCase(Get.find<AuthRepository>()));
    }
    if (!Get.isRegistered<VerifyOtpUseCase>()) {
      Get.lazyPut(() => VerifyOtpUseCase(Get.find<AuthRepository>()));
    }
    if (!Get.isRegistered<RequestNotificationPermissionUseCase>()) {
      Get.lazyPut(
        () => RequestNotificationPermissionUseCase(Get.find<AuthRepository>()),
      );
    }
    if (!Get.isRegistered<RequestLocationPermissionUseCase>()) {
      Get.lazyPut(
        () => RequestLocationPermissionUseCase(Get.find<AuthRepository>()),
      );
    }
    if (!Get.isRegistered<CompleteProfileUseCase>()) {
      Get.lazyPut(() => CompleteProfileUseCase(Get.find<AuthRepository>()));
    }
    if (!Get.isRegistered<AuthViewModel>()) {
      Get.put<AuthViewModel>(
        AuthViewModel(
          sendOtpUseCase: Get.find<SendOtpUseCase>(),
          verifyOtpUseCase: Get.find<VerifyOtpUseCase>(),
          requestNotificationPermissionUseCase:
              Get.find<RequestNotificationPermissionUseCase>(),
          requestLocationPermissionUseCase:
              Get.find<RequestLocationPermissionUseCase>(),
          completeProfileUseCase: Get.find<CompleteProfileUseCase>(),
        ),
      );
    }
  }
}
