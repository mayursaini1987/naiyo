import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Contract for authentication, permissions, and onboarding profile completion.
abstract interface class AuthRepository {
  Future<Result<AuthUser>> signInWithEmail({
    required String email,
    required String password,
    required UserRole role,
    bool isSignUp = false,
    String? name,
  });

  Future<Result<AuthUser>> signInWithSocial({
    required String provider,
    required UserRole role,
  });

  Future<Result<String?>> sendEmailVerificationCode({required String email});

  Future<Result<void>> verifyEmailCode({
    required String email,
    required String code,
  });

  Future<Result<void>> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<Result<String?>> sendOtp({required String phoneNumber});

  Future<Result<AuthUser>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  });

  Future<AppPermissionStatus> checkNotificationPermission();

  Future<Result<AppPermissionStatus>> requestNotificationPermission();

  Future<AppPermissionStatus> checkLocationPermission();

  Future<Result<AppPermissionStatus>> requestLocationPermission();

  Future<Result<AuthUser>> completeProfile({
    required String name,
    String? email,
    String? city,
    required String gender,
    required int age,
    String? profilePhotoUrl,
    PickedProfilePhoto? profilePhoto,
    bool removeProfilePhoto = false,
  });

  Future<Result<void>> signOut();
}
