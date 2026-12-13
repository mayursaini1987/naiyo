import 'package:naiyo/core/network/json_parsers.dart';

/// Domain entity representing the authenticated consumer's profile & preferences.
class CustomerProfile {
  const CustomerProfile({
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.location,
    required this.savedPaymentMethod,
    required this.memberTierLabel,
  });

  final String name;
  final String email;
  final String phoneNumber;
  final String location;
  final String savedPaymentMethod;
  final String memberTierLabel;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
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
    );
  }

  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'A';

  CustomerProfile copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? location,
    String? savedPaymentMethod,
    String? memberTierLabel,
  }) {
    return CustomerProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      location: location ?? this.location,
      savedPaymentMethod: savedPaymentMethod ?? this.savedPaymentMethod,
      memberTierLabel: memberTierLabel ?? this.memberTierLabel,
    );
  }
}
