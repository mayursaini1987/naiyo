import 'package:naiyo/core/errors/exceptions.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/datasources/auth_local_datasource.dart';
import 'package:naiyo/features/shared/auth/data/datasources/auth_remote_datasource.dart';
import 'package:naiyo/features/shared/auth/domain/entities/auth_user.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';
import 'package:naiyo/features/shared/auth/domain/repositories/auth_repository.dart';

/// Repository coordinating remote auth, local session storage, and OS permissions.
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required PermissionService permissionService,
  })  : _remote = remoteDataSource,
        _local = localDataSource,
        _permissions = permissionService;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final PermissionService _permissions;

  @override
  Future<Result<void>> sendOtp({required String phoneNumber}) async {
    try {
      await _remote.sendOtp(phoneNumber: phoneNumber);
      return const Success(null);
    } on ValidationException catch (e) {
      return ResultError(ValidationFailure(e.message));
    } catch (e) {
      return ResultError(ServerFailure('Could not send OTP: $e'));
    }
  }

  @override
  Future<Result<AuthUser>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  }) async {
    try {
      final response = await _remote.verifyOtp(
        phoneNumber: phoneNumber,
        otp: otp,
        role: role,
      );
      await _local.saveSession(token: response.token, user: response.user);
      return Success(response.user);
    } on ValidationException catch (e) {
      return ResultError(ValidationFailure(e.message));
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
      return ResultError(PermissionFailure('Notification permission failed: $e'));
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
      final sessionUser = _local.readSessionUser();
      if (sessionUser == null) {
        return const ResultError(
          CacheFailure('No active session found. Please login again.'),
        );
      }

      final updated = await _remote.updateProfile(
        currentUser: sessionUser,
        name: name,
        email: email,
        city: city,
      );
      await _local.saveSession(
        token: 'mock_token_${updated.id}',
        user: updated,
      );
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to save profile details: $e'));
    }
  }
}
