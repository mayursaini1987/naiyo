/// Distinguishes End-User and Salon Owner flows.
enum UserRole {
  customer('customer', 'Customer'),
  salonOwner('salonOwner', 'Salon Owner');

  const UserRole(this.storageValue, this.label);

  final String storageValue;
  final String label;

  /// Role identifier expected by the PHP/MySQL backend (`customer` or `owner`).
  String get apiValue => this == salonOwner ? 'owner' : 'customer';

  static UserRole fromString(String? raw) {
    return (raw == salonOwner.storageValue || raw == 'owner')
        ? salonOwner
        : customer;
  }
}
