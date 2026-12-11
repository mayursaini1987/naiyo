/// Represents a historical or newly initiated wallet payout transaction.
class OwnerPayoutRecord {
  const OwnerPayoutRecord({
    required this.id,
    required this.amount,
    required this.bankAccountMask,
    required this.dateLabel,
    required this.statusLabel,
  });

  final String id;
  final double amount;
  final String bankAccountMask;
  final String dateLabel;
  final String statusLabel;
}
