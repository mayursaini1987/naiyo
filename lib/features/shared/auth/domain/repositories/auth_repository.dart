import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/domain/entities/auth_user.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';

/// Contract for authentication, permissions, and onboarding profile completion.
abstract interface class AuthRepository {
  Future<Result<void>> sendOtp({required String phoneNumber});

  Future<Result<AuthUser>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  });

  Future<Result<AppPermissionStatus>> requestNotificationPermission();

  Future<Result<AppPermissionStatus>> requestLocationPermission();

  Future<Result<AuthUser>> completeProfile({
    required String name,
    String? email,
    String? city,
  });
}
