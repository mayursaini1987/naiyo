import 'package:naiyo/features/shared/auth/domain/entities/auth_user.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';

/// Data transfer object mapping JSON payloads to [AuthUser].
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.phoneNumber,
    required super.role,
    super.name,
    super.email,
    super.city,
    super.isOnboardingComplete,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      name: json['name'] as String?,
      email: json['email'] as String?,
      city: json['city'] as String?,
      isOnboardingComplete: json['is_onboarding_complete'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'role': role.storageValue,
      'name': name,
      'email': email,
      'city': city,
      'is_onboarding_complete': isOnboardingComplete,
    };
  }
}
