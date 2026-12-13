import 'package:naiyo/core/network/json_parsers.dart';

/// Represents a historical or newly initiated wallet payout transaction.
class MerchantPayoutRecord {
  const MerchantPayoutRecord({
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

  factory MerchantPayoutRecord.fromJson(Map<String, dynamic> json) {
    return MerchantPayoutRecord(
      id: parseJsonString(json['id']),
      amount: parseJsonDouble(json['amount']),
      bankAccountMask: parseJsonString(json['bankAccountMask'], '**** 4821'),
      dateLabel: parseJsonString(json['dateLabel'] ?? json['date_label']),
      statusLabel: parseJsonString(
        json['statusLabel'] ?? json['status'],
        'Pending',
      ),
    );
  }
}
