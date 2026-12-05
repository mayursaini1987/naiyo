import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository_impl.dart';
import 'package:naiyo/features/shared/splash/data/models/session_destination.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository_impl.dart';

void main() {
  group('Splash & Auth GetX repository flow', () {
    late InMemoryStorageService storage;
    late SplashRepository splashRepository;
    late AuthRepository authRepository;

    setUp(() {
      storage = InMemoryStorageService();
      splashRepository = SplashRepositoryImpl(storage);
      authRepository = AuthRepositoryImpl(
        storageService: storage,
        permissionService: DefaultPermissionService(),
      );
    });

    test('returns welcome when no auth token is cached', () async {
      final result = await splashRepository.checkSessionStatus();
      expect(result.isSuccess, isTrue);
      result.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.welcome),
      );
    });

    test('customer OTP + profile completion routes to customerHome on next launch',
        () async {
      final loginResult = await authRepository.verifyOtp(
        phoneNumber: '9876543210',
        otp: '1234',
        role: UserRole.customer,
      );
      expect(loginResult.isSuccess, isTrue);

      final profileResult = await authRepository.completeProfile(
        name: 'Aarav',
        city: 'Pune',
      );
      expect(profileResult.isSuccess, isTrue);

      final sessionResult = await splashRepository.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.customerHome),
      );
    });

    test('salon owner login without completed registration routes to ownerRegistration',
        () async {
      await authRepository.verifyOtp(
        phoneNumber: '9876543211',
        otp: '1234',
        role: UserRole.salonOwner,
      );

      expect(storage.readString(AppConstants.keyUserRole), 'salonOwner');

      final sessionResult = await splashRepository.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.ownerRegistration),
      );
    });
  });
}
