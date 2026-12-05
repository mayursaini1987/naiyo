import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/features/shared/auth/data/datasources/auth_local_datasource.dart';
import 'package:naiyo/features/shared/auth/data/datasources/auth_remote_datasource.dart';
import 'package:naiyo/features/shared/auth/data/repositories/auth_repository_impl.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:naiyo/features/shared/splash/data/datasources/splash_local_datasource.dart';
import 'package:naiyo/features/shared/splash/data/repositories/splash_repository_impl.dart';
import 'package:naiyo/features/shared/splash/domain/entities/session_destination.dart';
import 'package:naiyo/features/shared/splash/domain/usecases/check_session_status_usecase.dart';

void main() {
  group('Splash & Auth Clean Architecture flow', () {
    late InMemoryStorageService storage;
    late CheckSessionStatusUseCase checkSessionStatus;
    late VerifyOtpUseCase verifyOtp;
    late CompleteProfileUseCase completeProfile;

    setUp(() {
      storage = InMemoryStorageService();
      checkSessionStatus = CheckSessionStatusUseCase(
        SplashRepositoryImpl(SplashLocalDataSourceImpl(storage)),
      );

      final authRepo = AuthRepositoryImpl(
        remoteDataSource: AuthRemoteDataSourceImpl(),
        localDataSource: AuthLocalDataSourceImpl(storage),
        permissionService: DefaultPermissionService(),
      );
      verifyOtp = VerifyOtpUseCase(authRepo);
      completeProfile = CompleteProfileUseCase(authRepo);
    });

    test('returns welcome when no auth token is cached', () async {
      final result = await checkSessionStatus(const NoParams());
      expect(result.isSuccess, isTrue);
      result.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.welcome),
      );
    });

    test('customer OTP + profile completion routes to customerHome on next launch',
        () async {
      final loginResult = await verifyOtp(
        const VerifyOtpParams(
          phoneNumber: '9876543210',
          otp: '1234',
          role: UserRole.customer,
        ),
      );
      expect(loginResult.isSuccess, isTrue);

      final profileResult = await completeProfile(
        const CompleteProfileParams(name: 'Aarav', city: 'Pune'),
      );
      expect(profileResult.isSuccess, isTrue);

      final sessionResult = await checkSessionStatus(const NoParams());
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.customerHome),
      );
    });

    test('salon owner login without completed registration routes to ownerRegistration',
        () async {
      await verifyOtp(
        const VerifyOtpParams(
          phoneNumber: '9876543211',
          otp: '1234',
          role: UserRole.salonOwner,
        ),
      );

      expect(storage.readString(AppConstants.keyUserRole), 'salonOwner');

      final sessionResult = await checkSessionStatus(const NoParams());
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.ownerRegistration),
      );
    });
  });
}
