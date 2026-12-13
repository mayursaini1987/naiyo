/// Distinguishes End-User and Salon Merchant flows.
enum UserRole {
  consumer('consumer', 'Consumer'),
  merchant('merchant', 'Salon Merchant');

  const UserRole(this.storageValue, this.label);

  final String storageValue;
  final String label;

  /// Role identifier expected by the PHP/MySQL backend (`consumer` or `merchant`).
  String get apiValue => this == merchant ? 'merchant' : 'consumer';

  static UserRole fromString(String? raw) {
    return raw == merchant.storageValue ? merchant : consumer;
  }
}
