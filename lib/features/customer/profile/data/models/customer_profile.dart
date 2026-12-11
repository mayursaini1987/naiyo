/// Domain entity representing the authenticated customer's profile & preferences.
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

  String get initial => name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'A';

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
