import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Domain entity representing an authenticated NAIYO user.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.phoneNumber,
    required this.role,
    this.name,
    this.email,
    this.city,
    this.currentLocation,
    this.gender,
    this.age,
    this.profilePhotoUrl,
    this.isOnboardingComplete = false,
    this.isMerchantProfileUnderReview = false,
    this.isMerchantProfileRejected = false,
  });

  final String id;
  final String phoneNumber;
  final UserRole role;
  final String? name;
  final String? email;
  final String? city;

  /// Device-detected location used to discover salons near the user.
  /// Kept separate from [city], which is the profile's saved city/area.
  final String? currentLocation;
  final String? gender;
  final int? age;
  final String? profilePhotoUrl;
  final bool isOnboardingComplete;
  final bool isMerchantProfileUnderReview;
  final bool isMerchantProfileRejected;

  AuthUser copyWith({
    String? id,
    String? phoneNumber,
    UserRole? role,
    String? name,
    String? email,
    String? city,
    String? currentLocation,
    String? gender,
    int? age,
    String? profilePhotoUrl,
    bool? isOnboardingComplete,
    bool? isMerchantProfileUnderReview,
    bool? isMerchantProfileRejected,
  }) {
    return AuthUser(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
      city: city ?? this.city,
      currentLocation: currentLocation ?? this.currentLocation,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      isMerchantProfileUnderReview:
          isMerchantProfileUnderReview ?? this.isMerchantProfileUnderReview,
      isMerchantProfileRejected:
          isMerchantProfileRejected ?? this.isMerchantProfileRejected,
    );
  }
}
