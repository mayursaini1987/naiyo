import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/core/utils/profile_validators.dart';

/// Domain entity representing the authenticated consumer's profile & preferences.
class CustomerProfile {
  const CustomerProfile({
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.location,
    required this.savedPaymentMethod,
    required this.memberTierLabel,
    this.gender = '',
    this.age,
    this.profilePhotoUrl,
  });

  final String name;
  final String email;
  final String phoneNumber;
  final String location;
  final String savedPaymentMethod;
  final String memberTierLabel;
  final String gender;
  final int? age;
  final String? profilePhotoUrl;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    final rawPhoto =
        json['profilePhotoUrl'] ?? json['profile_photo_url'];
    final photoString = rawPhoto is String ? rawPhoto.trim() : '';
    return CustomerProfile(
      name: parseJsonString(json['name']),
      email: parseJsonString(json['email']),
      phoneNumber: parseJsonString(json['phoneNumber'] ?? json['phone_number']),
      location: parseJsonString(json['location'] ?? json['city']),
      savedPaymentMethod: parseJsonString(
        json['savedPaymentMethod'] ?? json['saved_payment_method'],
        'No payment method',
      ),
      memberTierLabel: parseJsonString(
        json['memberTierLabel'] ?? json['member_tier_label'],
        'Member',
      ),
      gender: ProfileValidators.normalizeGender(
            json['gender'] as String?,
          ) ??
          '',
      age: ProfileValidators.parseValidAge(json['age']),
      profilePhotoUrl: photoString.isNotEmpty ? photoString : null,
    );
  }

  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'A';

  bool get hasRequiredDemographics =>
      ProfileValidators.normalizeGender(gender) != null &&
      ProfileValidators.parseValidAge(age) != null;

  CustomerProfile copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? location,
    String? savedPaymentMethod,
    String? memberTierLabel,
    String? gender,
    int? age,
    String? profilePhotoUrl,
  }) {
    return CustomerProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      location: location ?? this.location,
      savedPaymentMethod: savedPaymentMethod ?? this.savedPaymentMethod,
      memberTierLabel: memberTierLabel ?? this.memberTierLabel,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
    );
  }
}
