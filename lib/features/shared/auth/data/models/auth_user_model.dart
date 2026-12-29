import 'package:naiyo/core/network/json_parsers.dart';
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
    super.currentLocation,
    super.gender,
    super.age,
    super.profilePhotoUrl,
    super.isOnboardingComplete,
    super.isMerchantProfileUnderReview,
    super.isMerchantProfileRejected,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    final rawOnboarding =
        json['isOnboardingComplete'] ?? json['is_onboarding_complete'];
    final isOnboardingComplete = switch (rawOnboarding) {
      bool b => b,
      num n => n != 0,
      _ => false,
    };
    final role = UserRole.fromString(json['role'] as String?);
    final rawReview = json['merchantProfileReview'];
    final review = rawReview is Map
        ? Map<String, dynamic>.from(rawReview)
        : const <String, dynamic>{};
    final reviewStatus = (review['status'] ?? '').toString().toLowerCase();
    final isMerchantProfileUnderReview =
        role == UserRole.merchant &&
        (parseJsonBool(review['isUnderReview']) ||
            reviewStatus == 'under_review' ||
            reviewStatus == 'submitted');
    final isMerchantProfileRejected =
        role == UserRole.merchant &&
        (parseJsonBool(review['isRejected']) || reviewStatus == 'rejected');

    return AuthUserModel(
      id: json['id'] as String? ?? '',
      phoneNumber:
          (json['phoneNumber'] ?? json['phone_number']) as String? ?? '',
      role: role,
      name: json['name'] as String?,
      email: json['email'] as String?,
      city: (json['city'] ?? json['location']) as String?,
      currentLocation:
          (json['currentLocation'] ?? json['current_location']) as String?,
      gender: ProfileValidators.normalizeGender(json['gender'] as String?),
      age: ProfileValidators.parseValidAge(json['age']),
      profilePhotoUrl:
          (json['profilePhotoUrl'] ?? json['profile_photo_url']) as String?,
      isOnboardingComplete: isOnboardingComplete,
      isMerchantProfileUnderReview: isMerchantProfileUnderReview,
      isMerchantProfileRejected: isMerchantProfileRejected,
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
      'currentLocation': currentLocation,
      'gender': gender,
      'age': age,
      'profilePhotoUrl': profilePhotoUrl,
      'isOnboardingComplete': isOnboardingComplete,
      'isMerchantProfileUnderReview': isMerchantProfileUnderReview,
      'isMerchantProfileRejected': isMerchantProfileRejected,
    };
  }
}
