import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/salon_owner/account/data/models/owner_account.dart';

class OwnerAccountModel extends OwnerAccount {
  const OwnerAccountModel({
    required super.id,
    required super.ownerName,
    required super.phoneNumber,
    required super.walletBalance,
    required super.coinsBalance,
    required super.bankAccountMask,
  });

  factory OwnerAccountModel.fromJson(Map<String, dynamic> json) {
    return OwnerAccountModel(
      id: parseJsonString(json['id']),
      ownerName: parseJsonString(
        json['ownerName'] ?? json['name'],
        'Salon Owner',
      ),
      phoneNumber: parseJsonString(
        json['phoneNumber'] ?? json['phone_number'],
      ),
      walletBalance: parseJsonDouble(json['walletBalance'] ?? json['balance']),
      coinsBalance: parseJsonInt(json['coinsBalance'], 480),
      bankAccountMask: parseJsonString(
        json['bankAccountMask'],
        '**** 4821',
      ),
    );
  }
}
