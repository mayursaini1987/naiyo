import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user_model.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository_impl.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';
import 'package:naiyo/features/shared/splash/data/models/session_destination.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository.dart';
import 'package:naiyo/features/shared/splash/data/repository/splash_repository_impl.dart';

class _FakeSocialAuthService implements SocialAuthService {
  SocialAuthProvider? lastProvider;
  bool shouldCancel = false;
  SocialAuthException? failureToThrow;
  bool signedOut = false;

  @override
  Future<SocialAuthAccount> signIn(SocialAuthProvider provider) async {
    lastProvider = provider;
    if (shouldCancel) {
      throw const SocialAuthCancelledException();
    }
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    return SocialAuthAccount(
      uid: 'fb_uid_${provider.id}',
      provider: provider,
      email: '${provider.id}@naiyo.app',
      displayName: '${provider.displayName} User',
      idToken: 'firebase_jwt_${provider.id}',
    );
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class _FakeApiClient implements ApiClient {
  _FakeApiClient({required this.secretToken});

  final String secretToken;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    return const ResultError(ServerFailure('Unexpected GET'));
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    return Success({
      'success': true,
      'message': 'OK',
      'data': {
        'token': secretToken,
        'user': {
          'id': 'u-99',
          'phoneNumber': '',
          'role': 'consumer',
          'email': 'logger@naiyo.app',
          'isOnboardingComplete': false,
        },
      },
    });
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    return const ResultError(ServerFailure('Unexpected PUT'));
  }
}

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

    test('returns landing when no auth token is cached', () async {
      final result = await splashRepository.checkSessionStatus();
      expect(result.isSuccess, isTrue);
      result.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.landing),
      );
    });

    test('consumer OTP + profile completion routes to customerHome on next launch',
        () async {
      final loginResult = await authRepository.verifyOtp(
        phoneNumber: '9876543210',
        otp: '1234',
        role: UserRole.consumer,
      );
      expect(loginResult.isSuccess, isTrue);

      final profileResult = await authRepository.completeProfile(
        name: 'Aarav',
        city: 'Pune',
        gender: 'Male',
        age: 26,
      );
      expect(profileResult.isSuccess, isTrue);

      final sessionResult = await splashRepository.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.customerHome),
      );
    });

    test('salon merchant login without completed registration routes to merchantRegistration',
        () async {
      await authRepository.verifyOtp(
        phoneNumber: '9876543211',
        otp: '1234',
        role: UserRole.merchant,
      );

      expect(storage.readString(AppConstants.keyUserRole), 'merchant');

      final sessionResult = await splashRepository.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.merchantRegistration),
      );
    });

    test('email sign-in persists consumer role and routes after profile setup',
        () async {
      final signInResult = await authRepository.signInWithEmail(
        email: 'user@naiyo.app',
        password: 'password123',
        role: UserRole.consumer,
      );
      expect(signInResult.isSuccess, isTrue);
      expect(storage.readString(AppConstants.keyUserRole), 'consumer');

      final profileResult = await authRepository.completeProfile(
        name: 'Aarav',
        email: 'user@naiyo.app',
        city: 'Pune',
        gender: 'Male',
        age: 26,
      );
      expect(profileResult.isSuccess, isTrue);

      final sessionResult = await splashRepository.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.customerHome),
      );
    });

    test('social sign-in persists merchant role for merchant registration',
        () async {
      final socialResult = await authRepository.signInWithSocial(
        provider: 'google',
        role: UserRole.merchant,
      );
      expect(socialResult.isSuccess, isTrue);
      expect(storage.readString(AppConstants.keyUserRole), 'merchant');

      final sessionResult = await splashRepository.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.merchantRegistration),
      );
    });

    test('email verification code validates email and 4-digit OTP', () async {
      final sendInvalid = await authRepository.sendEmailVerificationCode(
        email: 'invalid-email',
      );
      expect(sendInvalid.isFailure, isTrue);

      final sendValid = await authRepository.sendEmailVerificationCode(
        email: 'example@email.com',
      );
      expect(sendValid.isSuccess, isTrue);

      final shortCode = await authRepository.verifyEmailCode(
        email: 'example@email.com',
        code: '28',
      );
      expect(shortCode.isFailure, isTrue);

      final validCode = await authRepository.verifyEmailCode(
        email: 'example@email.com',
        code: '2841',
      );
      expect(validCode.isSuccess, isTrue);
    });

    test('resetPassword rejects previously used password and accepts a new one',
        () async {
      await authRepository.signInWithEmail(
        email: 'reset@naiyo.app',
        password: 'oldPassword1',
        role: UserRole.consumer,
      );

      final shortResult = await authRepository.resetPassword(
        email: 'reset@naiyo.app',
        newPassword: '123',
      );
      expect(shortResult.isFailure, isTrue);

      final samePasswordResult = await authRepository.resetPassword(
        email: 'reset@naiyo.app',
        newPassword: 'oldPassword1',
      );
      expect(samePasswordResult.isFailure, isTrue);

      final newPasswordResult = await authRepository.resetPassword(
        email: 'reset@naiyo.app',
        newPassword: 'newPassword2',
      );
      expect(newPasswordResult.isSuccess, isTrue);
    });

    test('social auth service handles Apple, Google, cancel, and signOut',
        () async {
      final fakeSocial = _FakeSocialAuthService();
      final wiredRepo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: DefaultPermissionService(),
        socialAuthService: fakeSocial,
      );

      for (final provider in ['apple', 'google']) {
        final result = await wiredRepo.signInWithSocial(
          provider: provider,
          role: UserRole.consumer,
        );
        expect(result.isSuccess, isTrue);
        expect(fakeSocial.lastProvider?.id, provider);
        expect(
          storage.readString(AppConstants.keyAuthToken),
          'firebase_jwt_$provider',
        );
        expect(
          storage.readString(AppConstants.keyUserEmail),
          '$provider@naiyo.app',
        );
      }

      fakeSocial.shouldCancel = true;
      final cancelResult = await wiredRepo.signInWithSocial(
        provider: 'apple',
        role: UserRole.consumer,
      );
      cancelResult.fold(
        onFailure: (f) => expect(f, isA<AuthCancelledFailure>()),
        onSuccess: (_) => fail('Expected cancellation failure'),
      );

      fakeSocial.shouldCancel = false;
      fakeSocial.failureToThrow = const SocialAuthException('Provider error');
      final errorResult = await wiredRepo.signInWithSocial(
        provider: 'google',
        role: UserRole.consumer,
      );
      errorResult.fold(
        onFailure: (f) => expect(f, isA<ServerFailure>()),
        onSuccess: (_) => fail('Expected server failure'),
      );

      final signOutResult = await wiredRepo.signOut();
      expect(signOutResult.isSuccess, isTrue);
      expect(fakeSocial.signedOut, isTrue);
      expect(storage.readString(AppConstants.keyAuthToken), isNull);
    });

    test('login flows emit console logs without leaking passwords or tokens',
        () async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };
      addTearDown(() => debugPrint = originalDebugPrint);

      const secretPassword = 'superSecretPassword123!';
      const secretToken = 'jwt_secret_token_value_999';

      final apiClient = _FakeApiClient(secretToken: secretToken);

      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: DefaultPermissionService(),
        apiClient: apiClient,
        socialAuthService: _FakeSocialAuthService(),
      );

      final emailResult = await repo.signInWithEmail(
        email: 'logger@naiyo.app',
        password: secretPassword,
        role: UserRole.consumer,
      );
      expect(emailResult.isSuccess, isTrue);

      final socialResult = await repo.signInWithSocial(
        provider: 'google',
        role: UserRole.consumer,
      );
      expect(socialResult.isSuccess, isTrue);

      final joinedLogs = logs.join('\n');
      expect(joinedLogs, contains('[Auth][Repo]'));
      expect(joinedLogs, contains('/auth/login'));
      expect(joinedLogs, contains('/auth/social'));
      expect(joinedLogs, contains('hasToken=true'));
      expect(joinedLogs, isNot(contains(secretPassword)));
      expect(joinedLogs, isNot(contains(secretToken)));
    });

    test(
        'SharedPreferencesStorageService keeps login session across app restarts without re-login',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefsFirstLaunch = await SharedPreferences.getInstance();
      final storageFirstLaunch =
          SharedPreferencesStorageService(prefsFirstLaunch);

      final authRepoFirstLaunch = AuthRepositoryImpl(
        storageService: storageFirstLaunch,
        permissionService:
            DefaultPermissionService(storageService: storageFirstLaunch),
      );

      final otpResult = await authRepoFirstLaunch.verifyOtp(
        phoneNumber: '9876543210',
        otp: '1234',
        role: UserRole.consumer,
      );
      expect(otpResult.isSuccess, isTrue);

      // Simulate cold restart reading back from SharedPreferences.
      final prefsSecondLaunch = await SharedPreferences.getInstance();
      final storageSecondLaunch =
          SharedPreferencesStorageService(prefsSecondLaunch);
      final splashSecondLaunch = SplashRepositoryImpl(storageSecondLaunch);

      final sessionResult = await splashSecondLaunch.checkSessionStatus();
      sessionResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (dest) => expect(dest, SessionDestination.customerHome),
      );
    });

    test(
        'remembered permissions skip duplicate prompts and survive signOut',
        () async {
      final countingPermissions = _CountingPermissionService();
      final repo = AuthRepositoryImpl(
        storageService: storage,
        permissionService: countingPermissions,
      );

      expect(
        (await repo.requestNotificationPermission()).isSuccess,
        isTrue,
      );
      expect(
        (await repo.requestLocationPermission()).isSuccess,
        isTrue,
      );
      expect(countingPermissions.notificationRequests, 1);
      expect(countingPermissions.locationRequests, 1);

      // Second request should use remembered state without re-prompting.
      expect(
        (await repo.requestNotificationPermission()).isSuccess,
        isTrue,
      );
      expect(
        (await repo.requestLocationPermission()).isSuccess,
        isTrue,
      );
      expect(countingPermissions.notificationRequests, 1);
      expect(countingPermissions.locationRequests, 1);

      await repo.signOut();
      expect(
        storage.readBool(AppConstants.keyNotificationPermissionGranted),
        isTrue,
      );
      expect(
        storage.readBool(AppConstants.keyLocationPermissionGranted),
        isTrue,
      );
    });

    test(
        'CurrentLocationService keeps selected location in memory and current-location storage only',
        () async {
      final locationService = CurrentLocationService(storageService: storage);
      expect(locationService.rememberedLocation, isNull);

      await storage.writeString(AppConstants.keyUserLocation, 'Jaipur');
      await locationService.rememberLocation('Indiranagar, Bengaluru');
      expect(locationService.rememberedLocation, 'Indiranagar, Bengaluru');
      expect(
        storage.readString(AppConstants.keyUserCurrentLocation),
        'Indiranagar, Bengaluru',
      );
      // The profile city key is not overwritten by current-location updates.
      expect(storage.readString(AppConstants.keyUserLocation), 'Jaipur');

      // A new service backed by the same storage restores location immediately.
      final nextService = CurrentLocationService(storageService: storage);
      expect(nextService.rememberedLocation, 'Indiranagar, Bengaluru');

      locationService.clearSessionMemory();
      await storage.remove(AppConstants.keyUserCurrentLocation);
      expect(locationService.rememberedLocation, isNull);
    });

    test('AuthUser keeps currentLocation separate from profile city in JSON',
        () {
      final user = AuthUserModel.fromJson({
        'id': 'u-1',
        'phoneNumber': '9876543210',
        'role': 'consumer',
        'city': 'Jaipur',
        'current_location': 'Vijay Nagar',
      });

      expect(user.city, 'Jaipur');
      expect(user.currentLocation, 'Vijay Nagar');

      final json = user.toJson();
      expect(json['city'], 'Jaipur');
      expect(json['currentLocation'], 'Vijay Nagar');
      expect(user.copyWith(currentLocation: 'Malviya Nagar').city, 'Jaipur');
      expect(
        user.copyWith(currentLocation: 'Malviya Nagar').currentLocation,
        'Malviya Nagar',
      );
    });

    test('pickCurrentLocationOption prefers the local area label', () {
      final options = CurrentLocationService.buildOptionsFromPlacemarks([
        const Placemark(
          thoroughfare: 'JLN Marg',
          subThoroughfare: '14',
          subLocality: 'Vijay Nagar',
          locality: 'Jaipur',
          subAdministrativeArea: 'Jaipur',
          administrativeArea: 'Rajasthan',
        ),
      ]);

      expect(
        CurrentLocationService.pickCurrentLocationOption(options)?.value,
        'Vijay Nagar',
      );
    });

    test(
        'completeProfile requires name, Male/Female gender, valid age, and city, and stores optional photo',
        () async {
      await authRepository.verifyOtp(
        phoneNumber: '9876543211',
        otp: '1234',
        role: UserRole.merchant,
      );

      final missingName = await authRepository.completeProfile(
        name: '   ',
        city: 'Jaipur',
        gender: 'Male',
        age: 30,
      );
      missingName.fold(
        onFailure: (f) => expect(f, isA<ValidationFailure>()),
        onSuccess: (_) => fail('Expected name validation failure'),
      );

      final missingGender = await authRepository.completeProfile(
        name: 'Rohan',
        city: 'Jaipur',
        gender: 'Other',
        age: 30,
      );
      missingGender.fold(
        onFailure: (f) => expect(f, isA<ValidationFailure>()),
        onSuccess: (_) => fail('Expected gender validation failure'),
      );

      final invalidAge = await authRepository.completeProfile(
        name: 'Rohan',
        city: 'Jaipur',
        gender: 'Male',
        age: 0,
      );
      invalidAge.fold(
        onFailure: (f) => expect(f, isA<ValidationFailure>()),
        onSuccess: (_) => fail('Expected age validation failure'),
      );

      final missingCity = await authRepository.completeProfile(
        name: 'Rohan',
        city: '   ',
        gender: 'Male',
        age: 30,
      );
      missingCity.fold(
        onFailure: (f) => expect(f, isA<ValidationFailure>()),
        onSuccess: (_) => fail('Expected city validation failure'),
      );

      final okResult = await authRepository.completeProfile(
        name: 'Rohan',
        city: 'Jaipur',
        gender: 'Male',
        age: 30,
        profilePhoto: PickedProfilePhoto(
          bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
          filename: 'avatar.png',
          mimeType: 'image/png',
        ),
      );
      expect(okResult.isSuccess, isTrue);
      okResult.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (user) {
          expect(user.gender, 'Male');
          expect(user.age, 30);
          expect(user.profilePhotoUrl, startsWith('data:image/png;base64,'));
          expect(user.isOnboardingComplete, isFalse);
        },
      );
    });
  });
}

class _CountingPermissionService implements PermissionService {
  int notificationRequests = 0;
  int locationRequests = 0;
  bool locationGranted = false;
  bool notificationGranted = false;

  @override
  Future<AppPermissionStatus> checkLocationPermission() async => locationGranted
      ? AppPermissionStatus.granted
      : AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async =>
      notificationGranted
      ? AppPermissionStatus.granted
      : AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    locationRequests++;
    locationGranted = true;
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    notificationRequests++;
    notificationGranted = true;
    return AppPermissionStatus.granted;
  }
}
