import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Data transfer object mapping JSON payloads to [AuthUser].
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.phoneNumber,
    required super.role,
    super.name,
    super.email,
    super.city,
    super.gender,
    super.age,
    super.profilePhotoUrl,
    super.isOnboardingComplete,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    final rawOnboarding =
        json['isOnboardingComplete'] ?? json['is_onboarding_complete'];
    final isOnboardingComplete = switch (rawOnboarding) {
      bool b => b,
      num n => n != 0,
      _ => false,
    };

    return AuthUserModel(
      id: json['id'] as String? ?? '',
      phoneNumber:
          (json['phoneNumber'] ?? json['phone_number']) as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      name: json['name'] as String?,
      email: json['email'] as String?,
      city: (json['city'] ?? json['location']) as String?,
      gender: ProfileValidators.normalizeGender(json['gender'] as String?),
      age: ProfileValidators.parseValidAge(json['age']),
      profilePhotoUrl:
          (json['profilePhotoUrl'] ?? json['profile_photo_url']) as String?,
      isOnboardingComplete: isOnboardingComplete,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'role': role.storageValue,
      'name': name,
      'email': email,
      'city': city,
      'gender': gender,
      'age': age,
      'profilePhotoUrl': profilePhotoUrl,
      'isOnboardingComplete': isOnboardingComplete,
    };
  }
}
