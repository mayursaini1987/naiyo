/// Distinguishes End-User and Salon Owner flows.
enum UserRole {
  customer('customer', 'Customer'),
  salonOwner('salonOwner', 'Salon Owner');

  const UserRole(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static UserRole fromString(String? raw) {
    return raw == salonOwner.storageValue ? salonOwner : customer;
  }
}
