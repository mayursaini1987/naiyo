import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';

/// Domain entity representing an authenticated NAIYO user.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.phoneNumber,
    required this.role,
    this.name,
    this.email,
    this.city,
    this.isOnboardingComplete = false,
  });

  final String id;
  final String phoneNumber;
  final UserRole role;
  final String? name;
  final String? email;
  final String? city;
  final bool isOnboardingComplete;

  AuthUser copyWith({
    String? id,
    String? phoneNumber,
    UserRole? role,
    String? name,
    String? email,
    String? city,
    bool? isOnboardingComplete,
  }) {
    return AuthUser(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
      city: city ?? this.city,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
    );
  }
}
