import 'package:naiyo/core/errors/exceptions.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user_model.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';

/// Remote API contract for OTP login and profile updates.
abstract interface class AuthRemoteDataSource {
  Future<void> sendOtp({required String phoneNumber});

  Future<({String token, AuthUserModel user})> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  });

  Future<AuthUserModel> updateProfile({
    required AuthUserModel currentUser,
    required String name,
    String? email,
    String? city,
  });
}

/// Stubbed remote data source ready to swap with live REST/Firebase backend.
final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  @override
  Future<void> sendOtp({required String phoneNumber}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (phoneNumber.trim().length < 10) {
      throw const ValidationException('Invalid mobile number.');
    }
  }

  @override
  Future<({String token, AuthUserModel user})> verifyOtp({
    required String phoneNumber,
    required String otp,
    required UserRole role,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (otp.trim().length < 4) {
      throw const ValidationException('Invalid OTP code.');
    }

    final user = AuthUserModel(
      id: 'usr_${phoneNumber.trim()}',
      phoneNumber: phoneNumber.trim(),
      role: role,
    );
    return (token: 'mock_token_${user.id}', user: user);
  }

  @override
  Future<AuthUserModel> updateProfile({
    required AuthUserModel currentUser,
    required String name,
    String? email,
    String? city,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return AuthUserModel(
      id: currentUser.id,
      phoneNumber: currentUser.phoneNumber,
      role: currentUser.role,
      name: name.trim(),
      email: email?.trim(),
      city: city?.trim(),
      isOnboardingComplete: currentUser.role == UserRole.customer,
    );
  }
}
