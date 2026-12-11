import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user_model.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';

/// Repository handling email/social/OTP auth, local session persistence, and OS permissions.
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required StorageService storageService,
    required PermissionService permissionService,
    SocialAuthService? socialAuthService,
  })  : _storage = storageService,
        _permissions = permissionService,
        _socialAuth = socialAuthService;

  final StorageService _storage;
  final PermissionService _permissions;
  final SocialAuthService? _socialAuth;

  @override
  Future<Result<AuthUser>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
    bool isSignUp = false,
    String? name,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final trimmedEmail = email.trim();
      if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
        return const ResultError(
          ValidationFailure('Please enter a valid email.'),
        );
      }
      if (password.length < 6) {
        return const ResultError(
          ValidationFailure('Password must be at least 6 characters.'),
        );
      }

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
      return ResultError(
        ValidationFailure('Unsupported social login provider: $provider'),
      );
    }

    try {
      final socialAuth = _socialAuth;
      if (socialAuth != null) {
        final account = await socialAuth.signIn(socialProvider);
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
      return ResultError(AuthCancelledFailure(e.message));
    } on SocialAuthException catch (e) {
      return ResultError(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return ResultError(ServerFailure('Social sign in failed: $e'));
    }
  }

  @override
  Future<Result<void>> sendEmailVerificationCode({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }
    final trimmedCode = code.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(trimmedCode)) {
      return const ResultError(
        ValidationFailure('Please enter the 4-digit verification code.'),
      );
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      return const ResultError(
        ValidationFailure('Please enter a valid email.'),
      );
    }
    if (newPassword.length < 6) {
      return const ResultError(
        ValidationFailure('Password must be at least 6 characters.'),
      );
    }
    final previousPassword = _storage.readString(_passwordKey(trimmedEmail));
    if (previousPassword != null && previousPassword == newPassword) {
      return const ResultError(
        ValidationFailure(
          'New password must be different from previously used passwords.',
        ),
      );
    }
    await _storage.writeString(_passwordKey(trimmedEmail), newPassword);
    return const Success(null);
  }

  String _passwordKey(String email) => 'auth_password_${email.toLowerCase()}';

  @override
  Future<Result<void>> sendOtp({required String phoneNumber}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (phoneNumber.trim().length < 10) {
      return const ResultError(ValidationFailure('Invalid mobile number.'));
    }
    return const Success(null);
  }

  @override
  Future<Result<AuthUser>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (otp.trim().length < 4) {
        return const ResultError(ValidationFailure('Invalid OTP code.'));
      }

      final user = AuthUserModel(
        id: 'usr_${phoneNumber.trim()}',
        phoneNumber: phoneNumber.trim(),
        role: role,
      );
      await _saveSession(token: 'mock_token_${user.id}', user: user);
      return Success(user);
    } catch (e) {
      return ResultError(ServerFailure('OTP verification failed: $e'));
    }
  }

  @override
  Future<Result<AppPermissionStatus>> requestNotificationPermission() async {
    try {
      final status = await _permissions.requestNotificationPermission();
      return Success(status);
    } catch (e) {
      return ResultError(
        PermissionFailure('Notification permission failed: $e'),
      );
    }
  }

  @override
  Future<Result<AppPermissionStatus>> requestLocationPermission() async {
    try {
      final status = await _permissions.requestLocationPermission();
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
  }) async {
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
      final updated = AuthUserModel(
        id: sessionUser.id,
        phoneNumber: sessionUser.phoneNumber,
        role: sessionUser.role,
        name: name.trim(),
        email: resolvedEmail,
        city: city?.trim(),
        isOnboardingComplete: sessionUser.role == UserRole.customer,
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
      await _socialAuth?.signOut();
      await _storage.remove(AppConstants.keyAuthToken);
      await _storage.remove(AppConstants.keyUserId);
      await _storage.remove(AppConstants.keyUserPhone);
      await _storage.remove(AppConstants.keyUserRole);
      await _storage.remove(AppConstants.keyUserName);
      await _storage.remove(AppConstants.keyUserEmail);
      await _storage.remove(AppConstants.keyUserLocation);
      await _storage.remove(AppConstants.keyOnboardingComplete);
      return const Success(null);
    } catch (e) {
      return ResultError(ServerFailure('Sign out failed: $e'));
    }
  }

  Future<void> _saveSession({
    required String token,
    required AuthUserModel user,
  }) async {
    await _storage.writeString(AppConstants.keyAuthToken, token);
    await _storage.writeString(AppConstants.keyUserId, user.id);
    await _storage.writeString(AppConstants.keyUserPhone, user.phoneNumber);
    await _storage.writeString(AppConstants.keyUserRole, user.role.storageValue);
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
    await _storage.writeBool(
      AppConstants.keyOnboardingComplete,
      user.isOnboardingComplete,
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
      isOnboardingComplete:
          _storage.readBool(AppConstants.keyOnboardingComplete) ?? false,
    );
  }
}
