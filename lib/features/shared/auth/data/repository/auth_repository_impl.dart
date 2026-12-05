import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user_model.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';

/// Repository handling OTP auth, local session persistence, and OS permissions.
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required StorageService storageService,
    required PermissionService permissionService,
  })  : _storage = storageService,
        _permissions = permissionService;

  final StorageService _storage;
  final PermissionService _permissions;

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
      final updated = AuthUserModel(
        id: sessionUser.id,
        phoneNumber: sessionUser.phoneNumber,
        role: sessionUser.role,
        name: name.trim(),
        email: email?.trim(),
        city: city?.trim(),
        isOnboardingComplete: sessionUser.role == UserRole.customer,
      );
      await _saveSession(
        token: 'mock_token_${updated.id}',
        user: updated,
      );
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to save profile details: $e'));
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
      isOnboardingComplete:
          _storage.readBool(AppConstants.keyOnboardingComplete) ?? false,
    );
  }
}
