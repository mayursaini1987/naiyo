import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/session_cleanup_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/auth_logger.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user_model.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/services/remembered_credentials_storage.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';

/// Repository handling email/social/OTP auth, local session persistence, and OS permissions.
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required StorageService storageService,
    required PermissionService permissionService,
    ApiClient? apiClient,
    SocialAuthService? socialAuthService,
  }) : _storage = storageService,
       _permissions = permissionService,
       _api = apiClient,
       _socialAuth = socialAuthService;

  final StorageService _storage;
  final PermissionService _permissions;
  final ApiClient? _api;
  final SocialAuthService? _socialAuth;

  @override
  Future<Result<AuthUser>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
    bool isSignUp = false,
    String? name,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      logAuth('Repo', 'signInWithEmail validation failed: invalid email');
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }
    if (password.length < 6) {
      logAuth('Repo', 'signInWithEmail validation failed: password < 6 chars');
      return const ResultError(
        ValidationFailure('Password must be at least 6 characters.'),
      );
    }

    final api = _api;
    if (api != null) {
      final endpoint = isSignUp
          ? ApiEndpoints.authRegister
          : ApiEndpoints.authLogin;
      final trimmedName = name?.trim();
      final body = <String, dynamic>{
        'email': trimmedEmail,
        'password': password,
        'role': role.apiValue,
        if (isSignUp && trimmedName != null && trimmedName.isNotEmpty)
          'name': trimmedName,
      };
      logAuth(
        'Repo',
        'Calling live API POST $endpoint | email=$trimmedEmail, role=${role.apiValue}, isSignUp=$isSignUp',
      );
      final response = await api.post(endpoint, body: body);
      return response.fold(
        onFailure: (failure) {
          logAuth(
            'Repo',
            'POST $endpoint failed | ${formatFailureForLog(failure)}',
          );
          return ResultError(failure);
        },
        onSuccess: (envelope) async {
          final user = await _persistAuthEnvelope(envelope, endpoint: endpoint);
          return Success(user);
        },
      );
    }

    logAuth(
      'Repo',
      'Using mock email ${isSignUp ? 'sign-up' : 'sign-in'} (ApiClient is null) | email=$trimmedEmail, role=${role.storageValue}',
    );
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final trimmedName = name?.trim();
      final sanitizedId = trimmedEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final user = AuthUserModel(
        id: 'usr_$sanitizedId',
        phoneNumber: '',
        name: (trimmedName != null && trimmedName.isNotEmpty)
            ? trimmedName
            : null,
        email: trimmedEmail,
        role: role,
      );
      await _saveSession(token: 'mock_token_${user.id}', user: user);
      await _storage.writeString(_passwordKey(trimmedEmail), password);
      return Success(user);
    } catch (e) {
      final action = isSignUp ? 'Sign up' : 'Sign in';
      logAuth('Repo', 'Mock $action failed: $e');
      return ResultError(ServerFailure('$action failed: $e'));
    }
  }

  @override
  Future<Result<AuthUser>> signInWithSocial({
    required String provider,
    required UserRole role,
  }) async {
    final socialProvider = SocialAuthProvider.tryFromString(provider);
    if (socialProvider == null) {
      logAuth('Repo', 'Unsupported social login provider: "$provider"');
      return ResultError(
        ValidationFailure('Unsupported social login provider: $provider'),
      );
    }

    try {
      final socialAuth = _socialAuth;
      SocialAuthAccount? account;
      if (socialAuth != null) {
        logAuth(
          'Repo',
          'Invoking SocialAuthService.signIn | provider=${socialProvider.id}, role=${role.storageValue}',
        );
        account = await socialAuth.signIn(socialProvider);
        logAuth(
          'Repo',
          'SocialAuthService returned account | provider=${socialProvider.id}, uid=${account.uid}, email=${account.email}, hasIdToken=${account.idToken?.isNotEmpty ?? false}',
        );
      } else {
        logAuth(
          'Repo',
          'SocialAuthService is null; skipping Firebase/native SDK sign-in for ${socialProvider.id}',
        );
      }

      final api = _api;
      if (api != null) {
        logAuth(
          'Repo',
          'Calling live API POST ${ApiEndpoints.authSocial} | provider=${socialProvider.id}, role=${role.apiValue}, hasSocialAccount=${account != null}',
        );
        final response = await api.post(
          ApiEndpoints.authSocial,
          body: {
            'provider': socialProvider.id,
            'role': role.apiValue,
            if (account != null) 'uid': account.uid,
            if (account?.email != null) 'email': account!.email,
            if (account?.displayName != null) 'name': account!.displayName,
            if (account?.phoneNumber != null)
              'phoneNumber': account!.phoneNumber,
          },
        );
        return await response.fold(
          onFailure: (failure) {
            logAuth(
              'Repo',
              'POST ${ApiEndpoints.authSocial} failed | ${formatFailureForLog(failure)}',
            );
            return ResultError(failure);
          },
          onSuccess: (envelope) async {
            final user = await _persistAuthEnvelope(
              envelope,
              endpoint: ApiEndpoints.authSocial,
            );
            return Success(user);
          },
        );
      }

      if (account != null) {
        logAuth(
          'Repo',
          'ApiClient is null; persisting Firebase social account locally | uid=${account.uid}, role=${role.storageValue}',
        );
        final user = AuthUserModel(
          id: account.uid,
          phoneNumber: account.phoneNumber ?? '',
          name: account.displayName,
          email: account.email,
          role: role,
        );
        final token = (account.idToken != null && account.idToken!.isNotEmpty)
            ? account.idToken!
            : 'firebase_uid_${account.uid}';
        await _saveSession(token: token, user: user);
        return Success(user);
      }

      logAuth(
        'Repo',
        'Using mock social sign-in (ApiClient and SocialAuthService are null) | provider=${socialProvider.id}, role=${role.storageValue}',
      );
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final user = AuthUserModel(
        id: 'usr_${socialProvider.id}_${role.storageValue}',
        phoneNumber: '',
        email: '${socialProvider.id}.user@naiyo.app',
        role: role,
      );
      await _saveSession(token: 'mock_token_${user.id}', user: user);
      return Success(user);
    } on SocialAuthCancelledException catch (e) {
      logAuth(
        'Repo',
        'Social sign-in cancelled | provider=${socialProvider.id}, message=${e.message}',
      );
      return ResultError(AuthCancelledFailure(e.message));
    } on SocialAuthException catch (e) {
      logAuth(
        'Repo',
        'SocialAuthException | provider=${socialProvider.id}, code=${e.code}, message=${e.message}',
      );
      return ResultError(ServerFailure(e.message, code: e.code));
    } catch (e) {
      logAuth(
        'Repo',
        'Unexpected social sign-in error | provider=${socialProvider.id}, error=$e',
      );
      return ResultError(ServerFailure('Social sign in failed: $e'));
    }
  }

  @override
  Future<Result<String?>> sendEmailVerificationCode({
    required String email,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      logAuth(
        'Repo',
        'sendEmailVerificationCode validation failed: invalid email',
      );
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }

    final api = _api;
    if (api != null) {
      logAuth(
        'Repo',
        'Calling live API POST ${ApiEndpoints.authSendOtp} (email) | email=$trimmed',
      );
      final response = await api.post(
        ApiEndpoints.authSendOtp,
        body: {'email': trimmed, 'purpose': 'email', 'digits': 4},
      );
      return response.fold(
        onFailure: (failure) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authSendOtp} (email) failed | ${formatFailureForLog(failure)}',
          );
          return ResultError(failure);
        },
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          final demoCode = data['demoCode']?.toString().trim();
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authSendOtp} (email) succeeded | hasDemoCode=${demoCode != null && demoCode.isNotEmpty}',
          );
          return Success(
            demoCode != null && demoCode.isNotEmpty ? demoCode : null,
          );
        },
      );
    }

    logAuth('Repo', 'Using mock sendEmailVerificationCode | email=$trimmed');
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const Success(null);
  }

  @override
  Future<Result<void>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      logAuth('Repo', 'verifyEmailCode validation failed: invalid email');
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }
    final trimmedCode = code.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(trimmedCode)) {
      logAuth('Repo', 'verifyEmailCode validation failed: code format invalid');
      return const ResultError(
        ValidationFailure('Please enter the 4-digit verification code.'),
      );
    }

    final api = _api;
    if (api != null) {
      logAuth(
        'Repo',
        'Calling live API POST ${ApiEndpoints.authVerifyOtp} (verifyOnly) | email=$trimmedEmail',
      );
      final response = await api.post(
        ApiEndpoints.authVerifyOtp,
        body: {'email': trimmedEmail, 'otp': trimmedCode, 'verifyOnly': true},
      );
      return response.fold(
        onFailure: (failure) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authVerifyOtp} (verifyOnly) failed | ${formatFailureForLog(failure)}',
          );
          return ResultError(failure);
        },
        onSuccess: (_) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authVerifyOtp} (verifyOnly) succeeded | email=$trimmedEmail',
          );
          return const Success(null);
        },
      );
    }

    logAuth('Repo', 'Using mock verifyEmailCode | email=$trimmedEmail');
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const Success(null);
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      logAuth('Repo', 'resetPassword validation failed: invalid email');
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }
    if (newPassword.length < 6) {
      logAuth('Repo', 'resetPassword validation failed: password < 6 chars');
      return const ResultError(
        ValidationFailure('Password must be at least 6 characters.'),
      );
    }

    final api = _api;
    if (api != null) {
      logAuth(
        'Repo',
        'Calling live API POST ${ApiEndpoints.authResetPassword} | email=$trimmedEmail',
      );
      final response = await api.post(
        ApiEndpoints.authResetPassword,
        body: {'email': trimmedEmail, 'newPassword': newPassword},
      );
      final resetResult = response.fold<Result<void>>(
        onFailure: (failure) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authResetPassword} failed | ${formatFailureForLog(failure)}',
          );
          return ResultError(failure);
        },
        onSuccess: (_) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authResetPassword} succeeded | email=$trimmedEmail',
          );
          return const Success(null);
        },
      );
      if (resetResult.isSuccess) {
        await RememberedCredentialsStorage.clearPasswordForEmail(
          _storage,
          email: trimmedEmail,
        );
      }
      return resetResult;
    }

    logAuth('Repo', 'Using mock resetPassword | email=$trimmedEmail');
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final previousPassword = _storage.readString(_passwordKey(trimmedEmail));
    if (previousPassword != null && previousPassword == newPassword) {
      logAuth('Repo', 'Mock resetPassword rejected: matches previous password');
      return const ResultError(
        ValidationFailure(
          'New password must be different from previously used passwords.',
        ),
      );
    }
    await _storage.writeString(_passwordKey(trimmedEmail), newPassword);
    await RememberedCredentialsStorage.clearPasswordForEmail(
      _storage,
      email: trimmedEmail,
    );
    return const Success(null);
  }

  String _passwordKey(String email) => 'auth_password_${email.toLowerCase()}';

  @override
  Future<Result<String?>> sendOtp({required String phoneNumber}) async {
    final trimmed = phoneNumber.trim();
    if (trimmed.length < 10) {
      logAuth(
        'Repo',
        'sendOtp validation failed: phone length < 10 ($trimmed)',
      );
      return const ResultError(ValidationFailure('Invalid mobile number.'));
    }

    final api = _api;
    if (api != null) {
      logAuth(
        'Repo',
        'Calling live API POST ${ApiEndpoints.authSendOtp} (phone) | phone=$trimmed',
      );
      final response = await api.post(
        ApiEndpoints.authSendOtp,
        body: {'phoneNumber': trimmed, 'purpose': 'phone', 'digits': 4},
      );
      return response.fold(
        onFailure: (failure) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authSendOtp} (phone) failed | ${formatFailureForLog(failure)}',
          );
          return ResultError(failure);
        },
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          final demoCode = data['demoCode']?.toString().trim();
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authSendOtp} (phone) succeeded | hasDemoCode=${demoCode != null && demoCode.isNotEmpty}',
          );
          return Success(
            demoCode != null && demoCode.isNotEmpty ? demoCode : null,
          );
        },
      );
    }

    logAuth('Repo', 'Using mock sendOtp (ApiClient is null) | phone=$trimmed');
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const Success(null);
  }

  @override
  Future<Result<AuthUser>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  }) async {
    final trimmedPhone = phoneNumber.trim();
    final trimmedOtp = otp.trim();
    if (trimmedOtp.length < 4) {
      logAuth('Repo', 'verifyOtp validation failed: otp length < 4');
      return const ResultError(ValidationFailure('Invalid OTP code.'));
    }

    final api = _api;
    if (api != null) {
      logAuth(
        'Repo',
        'Calling live API POST ${ApiEndpoints.authVerifyOtp} (phone) | phone=$trimmedPhone, role=${role.apiValue}',
      );
      final response = await api.post(
        ApiEndpoints.authVerifyOtp,
        body: {
          'phoneNumber': trimmedPhone,
          'otp': trimmedOtp,
          'role': role.apiValue,
        },
      );
      return response.fold(
        onFailure: (failure) {
          logAuth(
            'Repo',
            'POST ${ApiEndpoints.authVerifyOtp} (phone) failed | ${formatFailureForLog(failure)}',
          );
          return ResultError(failure);
        },
        onSuccess: (envelope) async {
          final user = await _persistAuthEnvelope(
            envelope,
            endpoint: ApiEndpoints.authVerifyOtp,
          );
          return Success(user);
        },
      );
    }

    logAuth(
      'Repo',
      'Using mock verifyOtp (ApiClient is null) | phone=$trimmedPhone, role=${role.storageValue}',
    );
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final user = AuthUserModel(
        id: 'usr_$trimmedPhone',
        phoneNumber: trimmedPhone,
        role: role,
      );
      await _saveSession(token: 'mock_token_${user.id}', user: user);
      return Success(user);
    } catch (e) {
      logAuth('Repo', 'Mock verifyOtp failed: $e');
      return ResultError(ServerFailure('OTP verification failed: $e'));
    }
  }

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async {
    if (_storage.readBool(AppConstants.keyNotificationPermissionGranted) ==
        true) {
      return AppPermissionStatus.granted;
    }
    final status = await _permissions.checkNotificationPermission();
    if (status == AppPermissionStatus.granted) {
      await _storage.writeBool(
        AppConstants.keyNotificationPermissionGranted,
        true,
      );
    }
    return status;
  }

  @override
  Future<Result<AppPermissionStatus>> requestNotificationPermission() async {
    try {
      if (_storage.readBool(AppConstants.keyNotificationPermissionGranted) ==
          true) {
        return const Success(AppPermissionStatus.granted);
      }
      final status = await _permissions.requestNotificationPermission();
      if (status == AppPermissionStatus.granted) {
        await _storage.writeBool(
          AppConstants.keyNotificationPermissionGranted,
          true,
        );
      }
      return Success(status);
    } catch (e) {
      return ResultError(
        PermissionFailure('Notification permission failed: $e'),
      );
    }
  }

  @override
  Future<AppPermissionStatus> checkLocationPermission() async {
    final status = await _permissions.checkLocationPermission();
    if (status == AppPermissionStatus.granted) {
      await _storage.writeBool(AppConstants.keyLocationPermissionGranted, true);
    }
    return status;
  }

  @override
  Future<Result<AppPermissionStatus>> requestLocationPermission() async {
    try {
      final alreadyGranted = await checkLocationPermission();
      if (alreadyGranted == AppPermissionStatus.granted) {
        return const Success(AppPermissionStatus.granted);
      }
      final status = await _permissions.requestLocationPermission();
      if (status == AppPermissionStatus.granted) {
        await _storage.writeBool(
          AppConstants.keyLocationPermissionGranted,
          true,
        );
      }
      return Success(status);
    } catch (e) {
      return ResultError(PermissionFailure('Location permission failed: $e'));
    }
  }

  @override
  Future<Result<AuthUser>> completeProfile({
    required String name,
    String? email,
    String? city,
    required String gender,
    required int age,
    String? profilePhotoUrl,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  }) async {
    final nameError = ProfileValidators.validateFullName(name);
    if (nameError != null) {
      return ResultError(ValidationFailure(nameError));
    }
    final normalizedGender = ProfileValidators.normalizeGender(gender);
    if (normalizedGender == null) {
      return const ResultError(
        ValidationFailure(
          'Please select how you identify yourself (Male or Female).',
        ),
      );
    }
    final validAge = ProfileValidators.parseValidAge(age);
    if (validAge == null) {
      return const ResultError(
        ValidationFailure('Please enter a valid age between 1 and 120.'),
      );
    }
    final cityError = ProfileValidators.validateCityOrArea(city);
    if (cityError != null) {
      return ResultError(ValidationFailure(cityError));
    }

    String? resolvedPhotoUrl;
    if (removeProfilePhoto) {
      resolvedPhotoUrl = '';
    } else if (profilePhoto != null) {
      final uploadResult = await uploadOrEncodeProfilePhoto(
        photo: profilePhoto,
        apiClient: _api,
      );
      String? failureMsg;
      uploadResult.fold(
        onFailure: (failure) => failureMsg = failure.message,
        onSuccess: (url) => resolvedPhotoUrl = url,
      );
      if (failureMsg != null) {
        return ResultError(ServerFailure(failureMsg!));
      }
    } else if (profilePhotoUrl != null && profilePhotoUrl.trim().isNotEmpty) {
      resolvedPhotoUrl = profilePhotoUrl.trim();
    }

    final api = _api;
    if (api != null) {
      final trimmedEmail = email?.trim();
      final trimmedCity = city?.trim();
      final response = await api.post(
        ApiEndpoints.authCompleteProfile,
        body: {
          'name': name.trim(),
          if (trimmedEmail != null && trimmedEmail.isNotEmpty)
            'email': trimmedEmail,
          if (trimmedCity != null && trimmedCity.isNotEmpty)
            'city': trimmedCity,
          'gender': normalizedGender,
          'age': validAge,
          'profilePhotoUrl': ?resolvedPhotoUrl,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) async {
          final user = AuthUserModel.fromJson(extractApiMap(envelope));
          final existingToken =
              _storage.readString(AppConstants.keyAuthToken) ?? '';
          await _saveSession(token: existingToken, user: user);
          return Success(user);
        },
      );
    }

    try {
      final sessionUser = _readSessionUser();
      if (sessionUser == null) {
        return const ResultError(
          CacheFailure('No active session found. Please login again.'),
        );
      }

      await Future<void>.delayed(const Duration(milliseconds: 200));
      final trimmedEmail = email?.trim();
      final resolvedEmail = (trimmedEmail != null && trimmedEmail.isNotEmpty)
          ? trimmedEmail
          : sessionUser.email;
      final effectivePhoto = removeProfilePhoto
          ? ''
          : (resolvedPhotoUrl ?? sessionUser.profilePhotoUrl);
      final updated = AuthUserModel(
        id: sessionUser.id,
        phoneNumber: sessionUser.phoneNumber,
        role: sessionUser.role,
        name: name.trim(),
        email: resolvedEmail,
        city: city?.trim(),
        currentLocation: sessionUser.currentLocation,
        gender: normalizedGender,
        age: validAge,
        profilePhotoUrl: (effectivePhoto != null && effectivePhoto.isNotEmpty)
            ? effectivePhoto
            : null,
        isOnboardingComplete: sessionUser.role == UserRole.consumer,
      );
      final existingToken = _storage.readString(AppConstants.keyAuthToken);
      await _saveSession(
        token: (existingToken != null && existingToken.isNotEmpty)
            ? existingToken
            : 'mock_token_${updated.id}',
        user: updated,
      );
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to save profile details: $e'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      final token = _storage.readString(AppConstants.keyAuthToken);
      logAuth(
        'Repo',
        'Signing out | hasApi=${_api != null}, hasToken=${token != null && token.isNotEmpty}',
      );
      await flushSessionAndLocalData(
        storage: _storage,
        apiClient: _api,
        socialAuth: _socialAuth,
        clearAllLocalStorage: false,
      );
      logAuth('Repo', 'Local session cleared');
      return const Success(null);
    } catch (e) {
      logAuth('Repo', 'Sign out failed: $e');
      return ResultError(ServerFailure('Sign out failed: $e'));
    }
  }

  Future<AuthUserModel> _persistAuthEnvelope(
    Map<String, dynamic> envelope, {
    required String endpoint,
  }) async {
    final data = extractApiMap(envelope);
    final token = data['token'] as String? ?? '';
    final userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : const <String, dynamic>{};
    final user = AuthUserModel.fromJson(userMap);
    logAuth(
      'Repo',
      'POST $endpoint parsed | userId=${user.id}, role=${user.role.storageValue}, hasToken=${token.isNotEmpty}, tokenLength=${token.length}, dataKeys=${data.keys.toList()}',
    );
    await _saveSession(token: token, user: user);
    return user;
  }

  Future<void> _saveSession({
    required String token,
    required AuthUserModel user,
  }) async {
    await _storage.writeString(AppConstants.keyAuthToken, token);
    await _storage.writeString(AppConstants.keyUserId, user.id);
    await _storage.writeString(AppConstants.keyUserPhone, user.phoneNumber);
    await _storage.writeString(
      AppConstants.keyUserRole,
      user.role.storageValue,
    );
    if (user.name != null) {
      await _storage.writeString(AppConstants.keyUserName, user.name!);
    }
    if (user.email != null) {
      await _storage.writeString(AppConstants.keyUserEmail, user.email!);
    }
    if (user.city != null && user.city!.trim().isNotEmpty) {
      await _storage.writeString(
        AppConstants.keyUserLocation,
        user.city!.trim(),
      );
    }
    final currentLocation = user.currentLocation?.trim();
    if (currentLocation != null && currentLocation.isNotEmpty) {
      await _storage.writeString(
        AppConstants.keyUserCurrentLocation,
        currentLocation,
      );
    } else {
      await _storage.remove(AppConstants.keyUserCurrentLocation);
    }
    if (user.gender != null && user.gender!.trim().isNotEmpty) {
      await _storage.writeString(
        AppConstants.keyUserGender,
        user.gender!.trim(),
      );
    }
    if (user.age != null) {
      await _storage.writeString(AppConstants.keyUserAge, user.age!.toString());
    }
    final photo = user.profilePhotoUrl?.trim();
    if (photo != null && photo.isNotEmpty) {
      await _storage.writeString(AppConstants.keyUserPhoto, photo);
    } else if (photo != null && photo.isEmpty) {
      await _storage.remove(AppConstants.keyUserPhoto);
    }
    await _storage.writeBool(
      AppConstants.keyOnboardingComplete,
      user.isOnboardingComplete,
    );
    await _storage.writeBool(
      AppConstants.keyMerchantUnderReview,
      user.isMerchantProfileUnderReview,
    );
    await _storage.writeBool(
      AppConstants.keyMerchantRejected,
      user.isMerchantProfileRejected,
    );
    logAuth(
      'Repo',
      'Session saved | userId=${user.id}, role=${user.role.storageValue}, hasToken=${token.isNotEmpty}, onboardingComplete=${user.isOnboardingComplete}',
    );
  }

  AuthUserModel? _readSessionUser() {
    final id = _storage.readString(AppConstants.keyUserId);
    final phone = _storage.readString(AppConstants.keyUserPhone);
    if (id == null || phone == null) return null;

    return AuthUserModel(
      id: id,
      phoneNumber: phone,
      role: UserRole.fromString(_storage.readString(AppConstants.keyUserRole)),
      name: _storage.readString(AppConstants.keyUserName),
      email: _storage.readString(AppConstants.keyUserEmail),
      city: _storage.readString(AppConstants.keyUserLocation),
      currentLocation: _storage.readString(AppConstants.keyUserCurrentLocation),
      gender: ProfileValidators.normalizeGender(
        _storage.readString(AppConstants.keyUserGender),
      ),
      age: ProfileValidators.parseValidAge(
        _storage.readString(AppConstants.keyUserAge),
      ),
      profilePhotoUrl: _storage.readString(AppConstants.keyUserPhoto),
      isOnboardingComplete:
          _storage.readBool(AppConstants.keyOnboardingComplete) ?? false,
      isMerchantProfileUnderReview:
          _storage.readBool(AppConstants.keyMerchantUnderReview) ?? false,
      isMerchantProfileRejected:
          _storage.readBool(AppConstants.keyMerchantRejected) ?? false,
    );
  }
}
